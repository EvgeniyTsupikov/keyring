import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'l10n/app_localizations.dart';
import 'pages/keyring_page.dart';
import 'pages/onboarding_page.dart';
import 'services/app_prefs.dart';
import 'services/device_authenticator.dart';
import 'widgets/app_lock_gate.dart';
import 'widgets/storage_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация Hive. Хранилище и ключ открывает StorageGate: при ошибке
  // он покажет экран с кнопкой «Повторить», а не упадёт до запуска UI.
  await Hive.initFlutter();
  
  // Загрузка настроек
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool(AppPrefs.darkThemeKey) ?? AppPrefs.defaultDark;
  final languageCode =
      prefs.getString(AppPrefs.languageKey) ?? AppPrefs.defaultLanguage;
  final onboardingDone = prefs.getBool(AppPrefs.onboardingDoneKey) ?? false;
  
  runApp(MyApp(
    initialDark: isDark,
    initialLocale: Locale(languageCode),
    onboardingDone: onboardingDone,
  ));
}

class MyApp extends StatefulWidget {
  final bool initialDark;
  final Locale initialLocale;

  /// Окно первого запуска уже пройдено.
  final bool onboardingDone;

  /// Проверка личности при входе; в тестах подменяется.
  final DeviceAuthenticator? authenticator;

  /// Открытие хранилища; в тестах подменяется.
  final Future<void> Function() openStorage;
  
  const MyApp({
    super.key,
    required this.initialDark,
    required this.initialLocale,
    this.onboardingDone = true,
    this.authenticator,
    this.openStorage = openStorageDefault,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDark;
  late Locale _locale;
  late bool _onboardingDone = widget.onboardingDone;
  late final DeviceAuthenticator _authenticator =
      widget.authenticator ?? LocalAuthDeviceAuthenticator();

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
      builder: (context, child) => _onboardingDone
          ? AppLockGate(
              authenticator: _authenticator,
              child: child ?? const SizedBox.shrink(),
            )
          : child ?? const SizedBox.shrink(),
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
