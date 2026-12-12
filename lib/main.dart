import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'l10n/app_localizations.dart';
import 'pages/keyring_page.dart';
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
  final isDark = prefs.getBool('isDarkTheme') ?? false;
  final languageCode = prefs.getString('languageCode') ?? 'ru';
  
  runApp(MyApp(
    initialDark: isDark,
    initialLocale: Locale(languageCode),
  ));
}

class MyApp extends StatefulWidget {
  final bool initialDark;
  final Locale initialLocale;

  /// Проверка личности при входе; в тестах подменяется.
  final DeviceAuthenticator? authenticator;

  /// Открытие хранилища; в тестах подменяется.
  final Future<void> Function() openStorage;
  
  const MyApp({
    super.key,
    required this.initialDark,
    required this.initialLocale,
    this.authenticator,
    this.openStorage = openStorageDefault,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDark;
  late Locale _locale;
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
      // Блокировка над навигатором — закрывает и открытые страницы.
      builder: (context, child) => AppLockGate(
        authenticator: _authenticator,
        child: child ?? const SizedBox.shrink(),
      ),
      home: StorageGate(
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
