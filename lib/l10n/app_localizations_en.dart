// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Keyring';

  @override
  String get lockTitle => 'Keyring is locked';

  @override
  String get lockReason => 'Confirm it\'s you to open Keyring';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get unlockFailed => 'Couldn\'t verify it\'s you. Please try again.';

  @override
  String get noDeviceLockTitle => 'This device is not protected';

  @override
  String get noDeviceLockBody =>
      'No screen lock (PIN, pattern, password or fingerprint) is set on this device, so Keyring can\'t be locked: anyone holding the phone will see your passwords. Set a screen lock in the device settings.';

  @override
  String get continueUnprotected => 'Continue without protection';

  @override
  String get storageOpenErrorTitle => 'Couldn\'t open the storage';

  @override
  String get storageOpenErrorBody =>
      'Nothing was changed or deleted. Try again or restart the app.';

  @override
  String get keyMissingTitle => 'Encryption key unavailable';

  @override
  String get keyMissingBody =>
      'There are saved entries, but the key to decrypt them is missing. No new key was created, so the entries are not lost. This can happen after moving data to another phone or resetting the screen lock.';

  @override
  String get retryButton => 'Try again';

  @override
  String get aboutAuthor => 'Author: Evgeniy Tsupikov';

  @override
  String get aboutLicense =>
      'Free software: GNU GPL v3 license; author attribution must be preserved. Source code: github.com/EvgeniyTsupikov/keyring';

  @override
  String get onboardingTitle => 'Welcome to Keyring';

  @override
  String get onboardingDescription =>
      'Keyring keeps your logins and passwords on this phone only — no servers, no cloud, no sync. Passwords are encrypted, and access is protected by your phone\'s fingerprint or PIN. Free and open-source software.';

  @override
  String get languageLabel => 'Language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingSettingsHint =>
      'You can change the language and theme in Settings.';
}
