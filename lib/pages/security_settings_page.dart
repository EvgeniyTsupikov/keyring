import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/device_authenticator.dart';
import '../services/security_settings.dart';
import '../widgets/security_scope.dart';
import 'pin_pages.dart';

/// Настройки → Безопасность: защита входа, способ входа, скриншоты.
///
/// Выключение защиты и смена способа входа требуют подтвердить личность
/// текущим способом.
class SecuritySettingsPage extends StatelessWidget {
  const SecuritySettingsPage({super.key});

  /// Подтверждение личности текущим способом входа.
  static Future<bool> _confirmIdentity(
    BuildContext context,
    SecuritySettings settings,
  ) async {
    if (!settings.lockEnabled) return true;
    if (settings.method == LockMethod.pin) {
      final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => VerifyPinPage(settings: settings)),
      );
      return ok ?? false;
    }
    final reason = AppLocalizations.of(context).confirmIdentityReason;
    final outcome = await AuthActivity.run(
      () => settings.authenticator.authenticate(reason),
    );
    // Блокировки экрана на телефоне нет — подтверждать нечем, защиты и так нет.
    return outcome != AuthOutcome.failed;
  }

  Future<void> _toggleLock(
    BuildContext context,
    SecuritySettings settings,
    bool enable,
  ) async {
    if (!enable && !await _confirmIdentity(context, settings)) return;
    await settings.setLockEnabled(enable);
  }

  Future<void> _choosePin(
    BuildContext context,
    SecuritySettings settings,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (!await _confirmIdentity(context, settings)) return;
    final pin = await navigator.push<String>(
      MaterialPageRoute(builder: (_) => const SetPinPage()),
    );
    if (pin == null) return;
    await settings.setPin(pin);
    messenger.showSnackBar(SnackBar(content: Text(l10n.pinSaved)));
  }

  Future<void> _chooseDevice(
    BuildContext context,
    SecuritySettings settings,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await _confirmIdentity(context, settings)) return;
    // Убеждаемся, что блокировка телефона есть и работает.
    final outcome = await AuthActivity.run(
      () => settings.authenticator.authenticate(l10n.confirmIdentityReason),
    );
    switch (outcome) {
      case AuthOutcome.success:
        await settings.useDeviceLock();
      case AuthOutcome.failed:
        break;
      case AuthOutcome.notAvailable:
        messenger.showSnackBar(SnackBar(content: Text(l10n.deviceLockMissing)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = SecurityScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityTitle)),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.lock),
            title: Text(l10n.lockEnabledTitle),
            subtitle: Text(l10n.lockEnabledSubtitle),
            value: settings.lockEnabled,
            onChanged: (v) => _toggleLock(context, settings, v),
          ),
          if (!settings.lockEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.lockDisabledWarning,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (settings.lockEnabled) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                l10n.lockMethodTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            RadioGroup<LockMethod>(
              groupValue: settings.method,
              onChanged: (method) {
                if (method == null || method == settings.method) return;
                if (method == LockMethod.pin) {
                  _choosePin(context, settings);
                } else {
                  _chooseDevice(context, settings);
                }
              },
              child: Column(
                children: [
                  RadioListTile<LockMethod>(
                    value: LockMethod.device,
                    title: Text(l10n.lockMethodDevice),
                    subtitle: Text(l10n.lockMethodDeviceSubtitle),
                  ),
                  RadioListTile<LockMethod>(
                    value: LockMethod.pin,
                    title: Text(l10n.lockMethodPin),
                    subtitle: Text(l10n.lockMethodPinSubtitle),
                  ),
                ],
              ),
            ),
            if (settings.method == LockMethod.pin) ...[
              ListTile(
                leading: const Icon(Icons.pin),
                title: Text(l10n.changePin),
                onTap: () => _choosePin(context, settings),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  l10n.pinForgotHint,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ],
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.screenshot),
            title: Text(l10n.allowScreenshotsTitle),
            subtitle: Text(l10n.allowScreenshotsSubtitle),
            value: settings.allowScreenshots,
            onChanged: settings.setAllowScreenshots,
          ),
        ],
      ),
    );
  }
}
