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

  @override
  String get securityTitle => 'Безопасность';

  @override
  String get securitySubtitle => 'Защита входа, скриншоты';

  @override
  String get lockEnabledTitle => 'Защита входа';

  @override
  String get lockEnabledSubtitle =>
      'Подтверждение личности при открытии приложения';

  @override
  String get lockDisabledWarning =>
      'Без защиты пароли увидит любой, кто откроет приложение на вашем телефоне.';

  @override
  String get lockMethodTitle => 'Способ входа';

  @override
  String get lockMethodDevice => 'Блокировка экрана телефона';

  @override
  String get lockMethodDeviceSubtitle =>
      'Отпечаток, лицо, PIN-код, пароль или графический ключ телефона';

  @override
  String get lockMethodPin => 'Отдельный PIN-код';

  @override
  String get lockMethodPinSubtitle => 'PIN-код только для Ключницы';

  @override
  String get changePin => 'Сменить PIN-код';

  @override
  String get pinForgotHint =>
      'Если забудете PIN-код, войти можно через блокировку экрана телефона.';

  @override
  String get allowScreenshotsTitle => 'Разрешить скриншоты';

  @override
  String get allowScreenshotsSubtitle =>
      'Если выключено, скриншоты и запись экрана запрещены, а в списке недавних приложений содержимое скрыто.';

  @override
  String get confirmIdentityReason =>
      'Подтвердите, что это вы, чтобы изменить защиту';

  @override
  String get deviceLockMissing =>
      'На телефоне не задана блокировка экрана. Задайте её в настройках телефона.';

  @override
  String get pinCreateTitle => 'Придумайте PIN-код';

  @override
  String get pinCreateHint => 'От 4 до 8 цифр';

  @override
  String get pinConfirmTitle => 'Повторите PIN-код';

  @override
  String get pinMismatch => 'PIN-коды не совпали. Попробуйте ещё раз.';

  @override
  String get pinSaved => 'PIN-код сохранён';

  @override
  String get pinEnterTitle => 'Введите PIN-код';

  @override
  String pinWrong(int count) {
    return 'Неверный PIN-код. Осталось попыток: $count';
  }

  @override
  String pinLockedOut(int seconds) {
    return 'Слишком много попыток. Подождите $seconds с.';
  }

  @override
  String get pinForgot => 'Забыли PIN-код?';

  @override
  String get pinForgotUnavailable =>
      'Без блокировки экрана телефона войти без PIN-кода нельзя.';

  @override
  String get pinForgotReason =>
      'Подтвердите, что это вы, чтобы войти без PIN-кода';

  @override
  String get pinDelete => 'Стереть цифру';

  @override
  String get pinSubmit => 'Готово';

  @override
  String get developerTitle => 'Для разработчика';

  @override
  String get debugLogTitle => 'Журнал отладки';

  @override
  String get debugLogSubtitle =>
      'События и ошибки приложения — без паролей и записей';

  @override
  String get debugLogEmpty => 'Журнал пуст';

  @override
  String get debugLogCopy => 'Копировать';

  @override
  String get debugLogCopied => 'Журнал скопирован';

  @override
  String get debugLogClear => 'Очистить';

  @override
  String get backupTitle => 'Резервная копия';

  @override
  String get backupSubtitle => 'Экспорт и импорт через файл';

  @override
  String get backupDescription =>
      'Копия — один файл, зашифрованный паролем, который вы зададите при экспорте. Без этого пароля файл не открыть, а восстановить пароль нельзя. Импорт добавляет записи к существующим и ничего не удаляет.';

  @override
  String get exportTitle => 'Экспорт';

  @override
  String get exportSubtitle => 'Сохранить все записи в зашифрованный файл';

  @override
  String get importTitle => 'Импорт';

  @override
  String get importSubtitle => 'Добавить записи из файла резервной копии';

  @override
  String get exportReason => 'Подтвердите, что это вы, чтобы выгрузить пароли';

  @override
  String get backupPasswordTitle => 'Пароль резервной копии';

  @override
  String get backupPasswordHint =>
      'Не короче 8 символов. Запомните его: без пароля копию не открыть.';

  @override
  String get backupPasswordField => 'Пароль';

  @override
  String get backupPasswordRepeat => 'Повторите пароль';

  @override
  String get backupPasswordEmpty => 'Введите пароль';

  @override
  String get backupPasswordTooShort => 'Не короче 8 символов';

  @override
  String get backupPasswordMismatch => 'Пароли не совпадают';

  @override
  String get cancel => 'Отмена';

  @override
  String get next => 'Далее';

  @override
  String get pleaseWait => 'Подождите…';

  @override
  String get exportSave => 'Сохранить на устройстве';

  @override
  String get exportShare => 'Отправить';

  @override
  String get exportSaved => 'Копия сохранена';

  @override
  String get exportEmpty => 'Нет записей для экспорта';

  @override
  String exportSkipped(int count) {
    return 'Не удалось расшифровать записей: $count. В копию они не попали.';
  }

  @override
  String get importPasswordTitle => 'Пароль от файла';

  @override
  String get importWrongPassword => 'Неверный пароль или файл повреждён';

  @override
  String get importBadFile => 'Это не файл резервной копии Ключницы';

  @override
  String get importTooLarge => 'Файл слишком большой';

  @override
  String importConfirm(int credentials, int folders) {
    return 'В файле записей: $credentials, папок: $folders. Добавить их к существующим? Ничего не удалится.';
  }

  @override
  String get importAdd => 'Добавить';

  @override
  String importDone(int added, int folders, int skipped) {
    return 'Добавлено записей: $added, папок: $folders. Пропущено дубликатов: $skipped.';
  }

  @override
  String get backupFailed =>
      'Не удалось выполнить операцию. Подробности — в журнале отладки.';
}
