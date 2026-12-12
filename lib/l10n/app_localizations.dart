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
