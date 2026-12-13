import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/security_settings.dart';
import '../widgets/pin_pad.dart';

/// Создание PIN-кода: ввод и повтор. Возвращает введённый PIN или `null`.
class SetPinPage extends StatefulWidget {
  const SetPinPage({super.key});

  @override
  State<SetPinPage> createState() => _SetPinPageState();
}

class _SetPinPageState extends State<SetPinPage> {
  final _pad = GlobalKey<PinPadState>();
  String? _first;
  bool _mismatch = false;

  void _submit(String pin) {
    if (_first == null) {
      setState(() {
        _first = pin;
        _mismatch = false;
      });
      _pad.currentState?.clear();
    } else if (_first == pin) {
      Navigator.of(context).pop(pin);
    } else {
      setState(() {
        _first = null;
        _mismatch = true;
      });
      _pad.currentState?.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lockMethodPin)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: PinPad(
            key: _pad,
            title: _first == null ? l10n.pinCreateTitle : l10n.pinConfirmTitle,
            message: _mismatch ? l10n.pinMismatch : l10n.pinCreateHint,
            isError: _mismatch,
            onSubmit: _submit,
          ),
        ),
      ),
    );
  }
}

/// Проверка текущего PIN-кода перед изменением защиты. Возвращает `true`,
/// если PIN верный.
class VerifyPinPage extends StatefulWidget {
  const VerifyPinPage({super.key, required this.settings});

  final SecuritySettings settings;

  @override
  State<VerifyPinPage> createState() => _VerifyPinPageState();
}

class _VerifyPinPageState extends State<VerifyPinPage> {
  final _pad = GlobalKey<PinPadState>();
  String? _message;
  bool _locked = false;
  Timer? _unlockTimer;

  @override
  void initState() {
    super.initState();
    widget.settings.lockoutRemaining().then(_lockFor);
  }

  @override
  void dispose() {
    _unlockTimer?.cancel();
    super.dispose();
  }

  void _lockFor(Duration wait) {
    if (!mounted || wait <= Duration.zero) return;
    setState(() {
      _locked = true;
      _message = AppLocalizations.of(
        context,
      ).pinLockedOut((wait.inMilliseconds / 1000).ceil());
    });
    _unlockTimer?.cancel();
    _unlockTimer = Timer(wait, () {
      if (mounted) {
        setState(() {
          _locked = false;
          _message = null;
        });
      }
    });
  }

  Future<void> _submit(String pin) async {
    final l10n = AppLocalizations.of(context);
    final result = await widget.settings.verifyPin(pin);
    if (!mounted) return;
    _pad.currentState?.clear();
    switch (result.status) {
      case PinStatus.ok:
        Navigator.of(context).pop(true);
      case PinStatus.wrong:
        setState(() => _message = l10n.pinWrong(result.attemptsLeft));
      case PinStatus.lockedOut:
        _lockFor(result.wait);
      case PinStatus.notSet:
        Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: PinPad(
            key: _pad,
            title: l10n.pinEnterTitle,
            message: _message,
            isError: _message != null,
            enabled: !_locked,
            onSubmit: _submit,
          ),
        ),
      ),
    );
  }
}
