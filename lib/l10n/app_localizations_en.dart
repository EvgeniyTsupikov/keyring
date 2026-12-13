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

  @override
  String get securityTitle => 'Security';

  @override
  String get securitySubtitle => 'App lock, screenshots';

  @override
  String get lockEnabledTitle => 'App lock';

  @override
  String get lockEnabledSubtitle => 'Confirm it\'s you when opening the app';

  @override
  String get lockDisabledWarning =>
      'Without app lock, anyone who opens the app on your phone will see your passwords.';

  @override
  String get lockMethodTitle => 'Unlock method';

  @override
  String get lockMethodDevice => 'Phone screen lock';

  @override
  String get lockMethodDeviceSubtitle =>
      'Your phone\'s fingerprint, face, PIN, password or pattern';

  @override
  String get lockMethodPin => 'Separate PIN';

  @override
  String get lockMethodPinSubtitle => 'A PIN just for Keyring';

  @override
  String get changePin => 'Change PIN';

  @override
  String get pinForgotHint =>
      'If you forget the PIN, you can unlock with your phone\'s screen lock.';

  @override
  String get allowScreenshotsTitle => 'Allow screenshots';

  @override
  String get allowScreenshotsSubtitle =>
      'When off, screenshots and screen recording are blocked and the app\'s content is hidden in recent apps.';

  @override
  String get confirmIdentityReason =>
      'Confirm it\'s you to change security settings';

  @override
  String get deviceLockMissing =>
      'No screen lock is set on this phone. Set one in the phone settings.';

  @override
  String get pinCreateTitle => 'Create a PIN';

  @override
  String get pinCreateHint => '4 to 8 digits';

  @override
  String get pinConfirmTitle => 'Repeat the PIN';

  @override
  String get pinMismatch => 'The PINs don\'t match. Try again.';

  @override
  String get pinSaved => 'PIN saved';

  @override
  String get pinEnterTitle => 'Enter your PIN';

  @override
  String pinWrong(int count) {
    return 'Wrong PIN. Attempts left: $count';
  }

  @override
  String pinLockedOut(int seconds) {
    return 'Too many attempts. Wait $seconds s.';
  }

  @override
  String get pinForgot => 'Forgot PIN?';

  @override
  String get pinForgotUnavailable =>
      'Without a phone screen lock you can\'t unlock without the PIN.';

  @override
  String get pinForgotReason => 'Confirm it\'s you to unlock without the PIN';

  @override
  String get pinDelete => 'Delete digit';

  @override
  String get pinSubmit => 'Done';

  @override
  String get developerTitle => 'For developers';

  @override
  String get debugLogTitle => 'Debug log';

  @override
  String get debugLogSubtitle =>
      'App events and errors — no passwords or entries';

  @override
  String get debugLogEmpty => 'The log is empty';

  @override
  String get debugLogCopy => 'Copy';

  @override
  String get debugLogCopied => 'Log copied';

  @override
  String get debugLogClear => 'Clear';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSubtitle => 'Export and import via file';

  @override
  String get backupDescription =>
      'A backup is a single file encrypted with a password you set when exporting. Without it the file can\'t be opened, and the password can\'t be recovered. Import adds entries to your current ones and deletes nothing.';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportSubtitle => 'Save all entries to an encrypted file';

  @override
  String get importTitle => 'Import';

  @override
  String get importSubtitle => 'Add entries from a backup file';

  @override
  String get exportReason => 'Confirm it\'s you to export your passwords';

  @override
  String get backupPasswordTitle => 'Backup password';

  @override
  String get backupPasswordHint =>
      'At least 8 characters. Remember it: without it the backup can\'t be opened.';

  @override
  String get backupPasswordField => 'Password';

  @override
  String get backupPasswordRepeat => 'Repeat password';

  @override
  String get backupPasswordEmpty => 'Enter the password';

  @override
  String get backupPasswordTooShort => 'At least 8 characters';

  @override
  String get backupPasswordMismatch => 'Passwords don\'t match';

  @override
  String get cancel => 'Cancel';

  @override
  String get next => 'Next';

  @override
  String get pleaseWait => 'Please wait…';

  @override
  String get exportSave => 'Save on device';

  @override
  String get exportShare => 'Send';

  @override
  String get exportSaved => 'Backup saved';

  @override
  String get exportEmpty => 'Nothing to export';

  @override
  String exportSkipped(int count) {
    return '$count entries couldn\'t be decrypted and were not included.';
  }

  @override
  String get importPasswordTitle => 'Backup file password';

  @override
  String get importWrongPassword => 'Wrong password or damaged file';

  @override
  String get importBadFile => 'This is not a Keyring backup file';

  @override
  String get importTooLarge => 'The file is too large';

  @override
  String importConfirm(int credentials, int folders) {
    return 'The file has $credentials entries and $folders folders. Add them to your current ones? Nothing will be deleted.';
  }

  @override
  String get importAdd => 'Add';

  @override
  String importDone(int added, int folders, int skipped) {
    return 'Added $added entries and $folders folders. Skipped $skipped duplicates.';
  }

  @override
  String get backupFailed =>
      'The operation failed. See the debug log for details.';
}
