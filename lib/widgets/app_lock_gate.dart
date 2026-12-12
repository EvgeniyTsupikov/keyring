import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/device_authenticator.dart';

/// Запирает всё приложение, пока пользователь не подтвердит личность.
///
/// Ставится в `MaterialApp.builder`, то есть над навигатором: экран блокировки
/// закрывает и открытые страницы редактирования. До первой разблокировки
/// содержимое не строится вовсе — записи не читаются и не расшифровываются.
/// При повторной блокировке оно остаётся в дереве (не теряет состояние), но не
/// рисуется и недоступно для экранного диктора.
///
/// Повторно запирает приложение, если оно было в фоне дольше [lockTimeout].
class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.authenticator,
    required this.child,
    this.lockTimeout = const Duration(seconds: 30),
    this.clock = DateTime.now,
  });

  final DeviceAuthenticator authenticator;
  final Widget child;
  final Duration lockTimeout;

  /// Источник текущего времени; в тестах подменяется.
  final DateTime Function() clock;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

enum _LockState { locked, unprotected, unlocked }

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  _LockState _state = _LockState.locked;
  bool _authInProgress = false;
  bool _lastAttemptFailed = false;

  /// Приложение уже открывалось в этом запуске.
  bool _everUnlocked = false;

  /// Пользователь уже согласился работать без блокировки экрана в этом запуске.
  bool _unprotectedAccepted = false;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Системное окно проверки само уводит приложение в фон — это не уход.
    if (_authInProgress) return;
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_state == _LockState.unlocked) {
          _backgroundedAt ??= widget.clock();
        }
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (_state == _LockState.unlocked &&
            since != null &&
            widget.clock().difference(since) >= widget.lockTimeout) {
          setState(() {
            _state = _LockState.locked;
            _lastAttemptFailed = false;
          });
          _unlock();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_authInProgress || !mounted) return;
    _authInProgress = true;
    final reason = AppLocalizations.of(context).lockReason;
    final AuthOutcome outcome;
    try {
      outcome = await widget.authenticator.authenticate(reason);
    } finally {
      _authInProgress = false;
    }
    if (!mounted) return;
    setState(() {
      switch (outcome) {
        case AuthOutcome.success:
          _state = _LockState.unlocked;
          _everUnlocked = true;
          _lastAttemptFailed = false;
        case AuthOutcome.failed:
          _lastAttemptFailed = true;
        case AuthOutcome.notAvailable:
          if (_unprotectedAccepted) {
            _state = _LockState.unlocked;
          } else {
            _state = _LockState.unprotected;
          }
      }
    });
  }

  void _continueUnprotected() {
    setState(() {
      _unprotectedAccepted = true;
      _everUnlocked = true;
      _state = _LockState.unlocked;
    });
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = _state == _LockState.unlocked;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_everUnlocked)
          Offstage(
            offstage: !unlocked,
            child: ExcludeSemantics(
              excluding: !unlocked,
              child: TickerMode(enabled: unlocked, child: widget.child),
            ),
          ),
        if (!unlocked)
          _state == _LockState.unprotected
              ? _UnprotectedScreen(onContinue: _continueUnprotected)
              : _LockScreen(
                  failed: _lastAttemptFailed,
                  onUnlock: _unlock,
                ),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.failed, required this.onUnlock});

  final bool failed;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock, size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  l10n.lockTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                if (failed) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.unlockFailed,
                    style: TextStyle(color: theme.colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(l10n.unlockButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnprotectedScreen extends StatelessWidget {
  const _UnprotectedScreen({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.noDeviceLockTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(l10n.noDeviceLockBody, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: onContinue,
                  child: Text(l10n.continueUnprotected),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
