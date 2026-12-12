// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Ключница';

  @override
  String get lockTitle => 'Ключница заблокирована';

  @override
  String get lockReason => 'Подтвердите, что это вы, чтобы открыть Ключницу';

  @override
  String get unlockButton => 'Разблокировать';

  @override
  String get unlockFailed =>
      'Не удалось подтвердить личность. Попробуйте ещё раз.';

  @override
  String get noDeviceLockTitle => 'Телефон не защищён';

  @override
  String get noDeviceLockBody =>
      'На телефоне не задана блокировка экрана (PIN-код, графический ключ, пароль или отпечаток), поэтому Ключницу нельзя запереть: пароли увидит любой, у кого в руках телефон. Задайте блокировку экрана в настройках телефона.';

  @override
  String get continueUnprotected => 'Продолжить без защиты';

  @override
  String get storageOpenErrorTitle => 'Не удалось открыть хранилище';

  @override
  String get storageOpenErrorBody =>
      'Данные не изменены и не удалены. Попробуйте ещё раз или перезапустите приложение.';

  @override
  String get keyMissingTitle => 'Ключ шифрования недоступен';

  @override
  String get keyMissingBody =>
      'Записи есть, но ключ для их расшифровки не найден. Новый ключ не создан, чтобы записи не пропали. Так бывает после переноса данных на другой телефон или сброса блокировки экрана.';

  @override
  String get retryButton => 'Повторить';

  @override
  String get aboutAuthor => 'Автор: Евгений Цупиков';

  @override
  String get aboutLicense =>
      'Свободная программа: лицензия GNU GPL v3 с требованием сохранять указание авторства. Исходный код: github.com/EvgeniyTsupikov/keyring';

  @override
  String get onboardingTitle => 'Добро пожаловать в Ключницу';

  @override
  String get onboardingDescription =>
      'Ключница хранит логины и пароли только на этом телефоне — без серверов, облака и синхронизации. Пароли зашифрованы, а вход защищён отпечатком или PIN-кодом телефона. Свободная программа с открытым кодом.';

  @override
  String get languageLabel => 'Язык';

  @override
  String get themeLabel => 'Тема';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get onboardingSettingsHint =>
      'Язык и тему можно поменять в настройках.';
}
