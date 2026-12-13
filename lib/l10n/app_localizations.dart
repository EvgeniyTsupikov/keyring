import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ключница'**
  String get appTitle;

  /// No description provided for @lockTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ключница заблокирована'**
  String get lockTitle;

  /// Текст в системном окне биометрии / PIN-кода
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что это вы, чтобы открыть Ключницу'**
  String get lockReason;

  /// No description provided for @unlockButton.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get unlockButton;

  /// No description provided for @unlockFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подтвердить личность. Попробуйте ещё раз.'**
  String get unlockFailed;

  /// No description provided for @noDeviceLockTitle.
  ///
  /// In ru, this message translates to:
  /// **'Телефон не защищён'**
  String get noDeviceLockTitle;

  /// No description provided for @noDeviceLockBody.
  ///
  /// In ru, this message translates to:
  /// **'На телефоне не задана блокировка экрана (PIN-код, графический ключ, пароль или отпечаток), поэтому Ключницу нельзя запереть: пароли увидит любой, у кого в руках телефон. Задайте блокировку экрана в настройках телефона.'**
  String get noDeviceLockBody;

  /// No description provided for @continueUnprotected.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить без защиты'**
  String get continueUnprotected;

  /// No description provided for @storageOpenErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть хранилище'**
  String get storageOpenErrorTitle;

  /// No description provided for @storageOpenErrorBody.
  ///
  /// In ru, this message translates to:
  /// **'Данные не изменены и не удалены. Попробуйте ещё раз или перезапустите приложение.'**
  String get storageOpenErrorBody;

  /// No description provided for @keyMissingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ключ шифрования недоступен'**
  String get keyMissingTitle;

  /// No description provided for @keyMissingBody.
  ///
  /// In ru, this message translates to:
  /// **'Записи есть, но ключ для их расшифровки не найден. Новый ключ не создан, чтобы записи не пропали. Так бывает после переноса данных на другой телефон или сброса блокировки экрана.'**
  String get keyMissingBody;

  /// No description provided for @retryButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retryButton;

  /// No description provided for @aboutAuthor.
  ///
  /// In ru, this message translates to:
  /// **'Автор: Евгений Цупиков'**
  String get aboutAuthor;

  /// No description provided for @aboutLicense.
  ///
  /// In ru, this message translates to:
  /// **'Свободная программа: лицензия GNU GPL v3 с требованием сохранять указание авторства. Исходный код: github.com/EvgeniyTsupikov/keyring'**
  String get aboutLicense;

  /// No description provided for @onboardingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добро пожаловать в Ключницу'**
  String get onboardingTitle;

  /// No description provided for @onboardingDescription.
  ///
  /// In ru, this message translates to:
  /// **'Ключница хранит логины и пароли только на этом телефоне — без серверов, облака и синхронизации. Пароли зашифрованы, а вход защищён отпечатком или PIN-кодом телефона. Свободная программа с открытым кодом.'**
  String get onboardingDescription;

  /// No description provided for @languageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get themeLabel;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @onboardingStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get onboardingStart;

  /// No description provided for @onboardingSettingsHint.
  ///
  /// In ru, this message translates to:
  /// **'Язык и тему можно поменять в настройках.'**
  String get onboardingSettingsHint;

  /// No description provided for @securityTitle.
  ///
  /// In ru, this message translates to:
  /// **'Безопасность'**
  String get securityTitle;

  /// No description provided for @securitySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Защита входа, скриншоты'**
  String get securitySubtitle;

  /// No description provided for @lockEnabledTitle.
  ///
  /// In ru, this message translates to:
  /// **'Защита входа'**
  String get lockEnabledTitle;

  /// No description provided for @lockEnabledSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение личности при открытии приложения'**
  String get lockEnabledSubtitle;

  /// No description provided for @lockDisabledWarning.
  ///
  /// In ru, this message translates to:
  /// **'Без защиты пароли увидит любой, кто откроет приложение на вашем телефоне.'**
  String get lockDisabledWarning;

  /// No description provided for @lockMethodTitle.
  ///
  /// In ru, this message translates to:
  /// **'Способ входа'**
  String get lockMethodTitle;

  /// No description provided for @lockMethodDevice.
  ///
  /// In ru, this message translates to:
  /// **'Блокировка экрана телефона'**
  String get lockMethodDevice;

  /// No description provided for @lockMethodDeviceSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Отпечаток, лицо, PIN-код, пароль или графический ключ телефона'**
  String get lockMethodDeviceSubtitle;

  /// No description provided for @lockMethodPin.
  ///
  /// In ru, this message translates to:
  /// **'Отдельный PIN-код'**
  String get lockMethodPin;

  /// No description provided for @lockMethodPinSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'PIN-код только для Ключницы'**
  String get lockMethodPinSubtitle;

  /// No description provided for @changePin.
  ///
  /// In ru, this message translates to:
  /// **'Сменить PIN-код'**
  String get changePin;

  /// No description provided for @pinForgotHint.
  ///
  /// In ru, this message translates to:
  /// **'Если забудете PIN-код, войти можно через блокировку экрана телефона.'**
  String get pinForgotHint;

  /// No description provided for @allowScreenshotsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Разрешить скриншоты'**
  String get allowScreenshotsTitle;

  /// No description provided for @allowScreenshotsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Если выключено, скриншоты и запись экрана запрещены, а в списке недавних приложений содержимое скрыто.'**
  String get allowScreenshotsSubtitle;

  /// No description provided for @confirmIdentityReason.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что это вы, чтобы изменить защиту'**
  String get confirmIdentityReason;

  /// No description provided for @deviceLockMissing.
  ///
  /// In ru, this message translates to:
  /// **'На телефоне не задана блокировка экрана. Задайте её в настройках телефона.'**
  String get deviceLockMissing;

  /// No description provided for @pinCreateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Придумайте PIN-код'**
  String get pinCreateTitle;

  /// No description provided for @pinCreateHint.
  ///
  /// In ru, this message translates to:
  /// **'От 4 до 8 цифр'**
  String get pinCreateHint;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Повторите PIN-код'**
  String get pinConfirmTitle;

  /// No description provided for @pinMismatch.
  ///
  /// In ru, this message translates to:
  /// **'PIN-коды не совпали. Попробуйте ещё раз.'**
  String get pinMismatch;

  /// No description provided for @pinSaved.
  ///
  /// In ru, this message translates to:
  /// **'PIN-код сохранён'**
  String get pinSaved;

  /// No description provided for @pinEnterTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите PIN-код'**
  String get pinEnterTitle;

  /// No description provided for @pinWrong.
  ///
  /// In ru, this message translates to:
  /// **'Неверный PIN-код. Осталось попыток: {count}'**
  String pinWrong(int count);

  /// No description provided for @pinLockedOut.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Подождите {seconds} с.'**
  String pinLockedOut(int seconds);

  /// No description provided for @pinForgot.
  ///
  /// In ru, this message translates to:
  /// **'Забыли PIN-код?'**
  String get pinForgot;

  /// No description provided for @pinForgotUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Без блокировки экрана телефона войти без PIN-кода нельзя.'**
  String get pinForgotUnavailable;

  /// No description provided for @pinForgotReason.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что это вы, чтобы войти без PIN-кода'**
  String get pinForgotReason;

  /// No description provided for @pinDelete.
  ///
  /// In ru, this message translates to:
  /// **'Стереть цифру'**
  String get pinDelete;

  /// No description provided for @pinSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get pinSubmit;

  /// No description provided for @developerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Для разработчика'**
  String get developerTitle;

  /// No description provided for @debugLogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Журнал отладки'**
  String get debugLogTitle;

  /// No description provided for @debugLogSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'События и ошибки приложения — без паролей и записей'**
  String get debugLogSubtitle;

  /// No description provided for @debugLogEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Журнал пуст'**
  String get debugLogEmpty;

  /// No description provided for @debugLogCopy.
  ///
  /// In ru, this message translates to:
  /// **'Копировать'**
  String get debugLogCopy;

  /// No description provided for @debugLogCopied.
  ///
  /// In ru, this message translates to:
  /// **'Журнал скопирован'**
  String get debugLogCopied;

  /// No description provided for @debugLogClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get debugLogClear;

  /// No description provided for @backupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт и импорт через файл'**
  String get backupSubtitle;

  /// No description provided for @backupDescription.
  ///
  /// In ru, this message translates to:
  /// **'Копия — один файл, зашифрованный паролем, который вы зададите при экспорте. Без этого пароля файл не открыть, а восстановить пароль нельзя. Импорт добавляет записи к существующим и ничего не удаляет.'**
  String get backupDescription;

  /// No description provided for @exportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт'**
  String get exportTitle;

  /// No description provided for @exportSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить все записи в зашифрованный файл'**
  String get exportSubtitle;

  /// No description provided for @importTitle.
  ///
  /// In ru, this message translates to:
  /// **'Импорт'**
  String get importTitle;

  /// No description provided for @importSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Добавить записи из файла резервной копии'**
  String get importSubtitle;

  /// No description provided for @exportReason.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что это вы, чтобы выгрузить пароли'**
  String get exportReason;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пароль резервной копии'**
  String get backupPasswordTitle;

  /// No description provided for @backupPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Не короче 8 символов. Запомните его: без пароля копию не открыть.'**
  String get backupPasswordHint;

  /// No description provided for @backupPasswordField.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get backupPasswordField;

  /// No description provided for @backupPasswordRepeat.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get backupPasswordRepeat;

  /// No description provided for @backupPasswordEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get backupPasswordEmpty;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Не короче 8 символов'**
  String get backupPasswordTooShort;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get backupPasswordMismatch;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @next.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get next;

  /// No description provided for @pleaseWait.
  ///
  /// In ru, this message translates to:
  /// **'Подождите…'**
  String get pleaseWait;

  /// No description provided for @exportSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить на устройстве'**
  String get exportSave;

  /// No description provided for @exportShare.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get exportShare;

  /// No description provided for @exportSaved.
  ///
  /// In ru, this message translates to:
  /// **'Копия сохранена'**
  String get exportSaved;

  /// No description provided for @exportEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Нет записей для экспорта'**
  String get exportEmpty;

  /// No description provided for @exportSkipped.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось расшифровать записей: {count}. В копию они не попали.'**
  String exportSkipped(int count);

  /// No description provided for @importPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пароль от файла'**
  String get importPasswordTitle;

  /// No description provided for @importWrongPassword.
  ///
  /// In ru, this message translates to:
  /// **'Неверный пароль или файл повреждён'**
  String get importWrongPassword;

  /// No description provided for @importBadFile.
  ///
  /// In ru, this message translates to:
  /// **'Это не файл резервной копии Ключницы'**
  String get importBadFile;

  /// No description provided for @importTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Файл слишком большой'**
  String get importTooLarge;

  /// No description provided for @importConfirm.
  ///
  /// In ru, this message translates to:
  /// **'В файле записей: {credentials}, папок: {folders}. Добавить их к существующим? Ничего не удалится.'**
  String importConfirm(int credentials, int folders);

  /// No description provided for @importAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get importAdd;

  /// No description provided for @importDone.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено записей: {added}, папок: {folders}. Пропущено дубликатов: {skipped}.'**
  String importDone(int added, int folders, int skipped);

  /// No description provided for @backupFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить операцию. Подробности — в журнале отладки.'**
  String get backupFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
