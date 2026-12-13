import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../pages/pin_pages.dart';
import '../services/device_authenticator.dart';
import '../services/security_settings.dart';

/// Подтверждение личности текущим способом входа перед важным действием
/// (выключение защиты, экспорт паролей).
///
/// Защита выключена или на телефоне нет блокировки экрана — подтверждать
/// нечем, возвращает `true`.
Future<bool> confirmIdentity(
  BuildContext context,
  SecuritySettings settings, {
  String? reason,
}) async {
  if (!settings.lockEnabled) return true;
  if (settings.method == LockMethod.pin) {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => VerifyPinPage(settings: settings)),
    );
    return ok ?? false;
  }
  final text = reason ?? AppLocalizations.of(context).confirmIdentityReason;
  final outcome = await AuthActivity.run(
    () => settings.authenticator.authenticate(text),
  );
  return outcome != AuthOutcome.failed;
}
