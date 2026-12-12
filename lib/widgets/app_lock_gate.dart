import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/debug_log.dart';
import '../services/device_authenticator.dart';
import '../services/security_settings.dart';
import 'pin_pad.dart';

/// Запирает всё приложение, пока пользователь не подтвердит личность.
///
/// Ставится в `MaterialApp.builder`, то есть над навигатором: экран блокировки
/// закрывает и открытые страницы редактирования. До первой разблокировки
/// содержимое не строится вовсе — записи не читаются и не расшифровываются.
/// При повторной блокировке оно остаётся в дереве (не теряет состояние), но не
/// рисуется и недоступно для экранного диктора.
///
/// Способ входа и сама защита берутся из [settings] и применяются сразу.
/// Повторно запирает приложение, если оно было в фоне дольше [lockTimeout].
class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.settings,
    required this.child,
    this.lockTimeout = const Duration(seconds: 30),
    this.clock = DateTime.now,
  });

  final SecuritySettings settings;
  final Widget child;
  final Duration lockTimeout;

  /// Источник текущего времени; в тестах подменяется.
  final DateTime Function() clock;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

enum _LockState { locked, unprotected, unlocked }

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  late _LockState _state = widget.settings.lockEnabled
      ? _LockState.locked
      : _LockState.unlocked;
  bool _lastAttemptFailed = false;

  /// Приложение уже открывалось в этом запуске.
  late bool _everUnlocked = !widget.settings.lockEnabled;

  /// Пользователь уже согласился работать без блокировки экрана в этом запуске.
  bool _unprotectedAccepted = false;
  DateTime? _backgroundedAt;

  SecuritySettings get _settings => widget.settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_onSettingsChanged);
    if (_state == _LockState.locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startUnlock());
    }
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onSettingsChanged() {
    // Защиту выключили — открываемся. Включили или сменили способ — приложение
    // уже открыто, запрёмся при следующем уходе в фон.
    if (!_settings.lockEnabled && _state != _LockState.unlocked) {
      setState(_markUnlocked);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Системное окно проверки само уводит приложение в фон — это не уход.
    if (AuthActivity.active) return;
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_state == _LockState.unlocked) {
          _backgroundedAt ??= widget.clock();
        }
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (_settings.lockEnabled &&
            _state == _LockState.unlocked &&
            since != null &&
            widget.clock().difference(since) >= widget.lockTimeout) {
          DebugLog.instance.add('Повторная блокировка после фона');
          setState(() {
            _state = _LockState.locked;
            _lastAttemptFailed = false;
          });
          _startUnlock();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  void _markUnlocked() {
    _state = _LockState.unlocked;
    _everUnlocked = true;
    _lastAttemptFailed = false;
  }

  /// Для PIN-кода ждём ввода, для блокировки телефона — сразу спрашиваем.
  void _startUnlock() {
    if (_settings.method == LockMethod.device) _unlockWithDevice();
  }

  Future<void> _unlockWithDevice() async {
    if (AuthActivity.active || !mounted) return;
    final reason = AppLocalizations.of(context).lockReason;
    final outcome = await AuthActivity.run(
      () => _settings.authenticator.authenticate(reason),
    );
    DebugLog.instance.add('Вход через блокировку телефона: ${outcome.name}');
    if (!mounted) return;
    setState(() {
      switch (outcome) {
        case AuthOutcome.success:
          _markUnlocked();
        case AuthOutcome.failed:
          _lastAttemptFailed = true;
        case AuthOutcome.notAvailable:
          if (_unprotectedAccepted) {
            _markUnlocked();
          } else {
            _state = _LockState.unprotected;
          }
      }
    });
  }

  void _continueUnprotected() {
    DebugLog.instance.add('Вход без защиты: на телефоне нет блокировки экрана');
    setState(() {
      _unprotectedAccepted = true;
      _markUnlocked();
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
          switch (_state) {
            _LockState.unprotected => _UnprotectedScreen(
              onContinue: _continueUnprotected,
            ),
            _ when _settings.method == LockMethod.pin => _PinLockScreen(
              settings: _settings,
              onUnlocked: () => setState(_markUnlocked),
            ),
            _ => _LockScreen(
              failed: _lastAttemptFailed,
              onUnlock: _unlockWithDevice,
            ),
          },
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

/// Вход по отдельному PIN-коду; «Забыли PIN-код?» — через блокировку телефона.
class _PinLockScreen extends StatefulWidget {
  const _PinLockScreen({required this.settings, required this.onUnlocked});

  final SecuritySettings settings;
  final VoidCallback onUnlocked;

  @override
  State<_PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<_PinLockScreen> {
  final _pad = GlobalKey<PinPadState>();
  String? _message;
  bool _isError = false;
  Duration _wait = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.settings.lockoutRemaining().then(_startWait);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Пауза после серии неверных попыток: клавиатура выключена, идёт отсчёт.
  void _startWait(Duration wait) {
    if (!mounted || wait <= Duration.zero) return;
    final until = DateTime.now().add(wait);
    _timer?.cancel();
    void tick() {
      final left = until.difference(DateTime.now());
      if (!mounted) return;
      setState(() {
        _wait = left.isNegative ? Duration.zero : left;
        _isError = true;
        _message = _wait > Duration.zero
            ? AppLocalizations.of(
                context,
              ).pinLockedOut((_wait.inMilliseconds / 1000).ceil())
            : null;
      });
      if (_wait == Duration.zero) _timer?.cancel();
    }

    tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  Future<void> _submit(String pin) async {
    final l10n = AppLocalizations.of(context);
    final result = await widget.settings.verifyPin(pin);
    if (!mounted) return;
    _pad.currentState?.clear();
    switch (result.status) {
      case PinStatus.ok:
        DebugLog.instance.add('Вход по PIN-коду');
        widget.onUnlocked();
      case PinStatus.wrong:
        setState(() {
          _isError = true;
          _message = l10n.pinWrong(result.attemptsLeft);
        });
      case PinStatus.lockedOut:
        _startWait(result.wait);
      case PinStatus.notSet:
        // Хеш пропал — входим через телефон.
        _forgot();
    }
  }

  Future<void> _forgot() async {
    final l10n = AppLocalizations.of(context);
    final outcome = await AuthActivity.run(
      () => widget.settings.authenticator.authenticate(l10n.pinForgotReason),
    );
    DebugLog.instance.add('«Забыли PIN-код»: ${outcome.name}');
    if (!mounted) return;
    switch (outcome) {
      case AuthOutcome.success:
        widget.onUnlocked();
      case AuthOutcome.failed:
        break;
      case AuthOutcome.notAvailable:
        setState(() {
          _isError = true;
          _message = l10n.pinForgotUnavailable;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: PinPad(
              key: _pad,
              title: l10n.pinEnterTitle,
              message: _message,
              isError: _isError,
              enabled: _wait == Duration.zero,
              onSubmit: _submit,
              footer: TextButton(
                onPressed: _forgot,
                child: Text(l10n.pinForgot),
              ),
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
