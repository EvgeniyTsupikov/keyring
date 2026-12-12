import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'l10n/app_localizations.dart';
import 'pages/keyring_page.dart';
import 'pages/onboarding_page.dart';
import 'services/app_prefs.dart';
import 'services/debug_log.dart';
import 'services/security_settings.dart';
import 'widgets/app_lock_gate.dart';
import 'widgets/security_scope.dart';
import 'widgets/storage_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Необработанные ошибки — в журнал отладки (без пользовательских данных).
  final log = DebugLog.instance;
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    log.error('Flutter', details.exception);
    previousOnError?.call(details);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    log.error('Необработанная ошибка', error);
    return false;
  };
  log.add('Запуск приложения');
  
  // Инициализация Hive. Хранилище и ключ открывает StorageGate: при ошибке
  // он покажет экран с кнопкой «Повторить», а не упадёт до запуска UI.
  await Hive.initFlutter();
  
  // Загрузка настроек
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool(AppPrefs.darkThemeKey) ?? AppPrefs.defaultDark;
  final languageCode =
      prefs.getString(AppPrefs.languageKey) ?? AppPrefs.defaultLanguage;
  final onboardingDone = prefs.getBool(AppPrefs.onboardingDoneKey) ?? false;

  final security = SecuritySettings();
  await security.load();
  
  runApp(MyApp(
    initialDark: isDark,
    initialLocale: Locale(languageCode),
    onboardingDone: onboardingDone,
    security: security,
  ));
}

class MyApp extends StatefulWidget {
  final bool initialDark;
  final Locale initialLocale;

  /// Окно первого запуска уже пройдено.
  final bool onboardingDone;

  /// Настройки безопасности (защита входа, способ, скриншоты).
  final SecuritySettings? security;

  /// Открытие хранилища; в тестах подменяется.
  final Future<void> Function() openStorage;
  
  const MyApp({
    super.key,
    required this.initialDark,
    required this.initialLocale,
    this.onboardingDone = true,
    this.security,
    this.openStorage = openStorageDefault,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDark;
  late Locale _locale;
  late bool _onboardingDone = widget.onboardingDone;
  late final SecuritySettings _security = widget.security ?? SecuritySettings();

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialDark;
    _locale = widget.initialLocale;
  }

  void _toggleTheme(bool dark) {
    setState(() {
      _isDark = dark;
    });
  }

  void _changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Блокировка над навигатором — закрывает и открытые страницы. В окне
      // первого запуска секретов нет, поэтому оно показывается до блокировки.
      builder: (context, child) => SecurityScope(
        settings: _security,
        child: _onboardingDone
            ? AppLockGate(
                settings: _security,
                child: child ?? const SizedBox.shrink(),
              )
            : child ?? const SizedBox.shrink(),
      ),
      home: !_onboardingDone
          ? OnboardingPage(
              isDark: _isDark,
              locale: _locale,
              onThemeChanged: _toggleTheme,
              onLanguageChanged: _changeLanguage,
              onDone: () => setState(() => _onboardingDone = true),
            )
          : StorageGate(
        open: widget.openStorage,
        builder: (context) => KeyRingPage(
          onThemeChanged: _toggleTheme,
          onLanguageChanged: _changeLanguage,
          currentLocale: _locale,
        ),
      ),
    );
  }
}
