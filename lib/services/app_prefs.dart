/// Ключи и значения по умолчанию для настроек в `SharedPreferences`.
abstract final class AppPrefs {
  static const String darkThemeKey = 'isDarkTheme';
  static const String languageKey = 'languageCode';

  /// Окно первого запуска уже пройдено.
  static const String onboardingDoneKey = 'onboardingDone';

  /// Тема по умолчанию — тёмная.
  static const bool defaultDark = true;
  static const String defaultLanguage = 'ru';
}
