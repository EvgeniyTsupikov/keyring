import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/security_settings.dart';

/// Ввод PIN-кода: точки и цифровая клавиатура.
///
/// Своя клавиатура вместо текстового поля: работает и над навигатором (на
/// экране блокировки нет Overlay для поля ввода), и не попадает в подсказки
/// системной клавиатуры.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onSubmit,
    this.message,
    this.isError = false,
    this.enabled = true,
    this.footer,
  });

  final String title;

  /// Вызывается с введённым PIN-кодом по кнопке «Готово».
  final ValueChanged<String> onSubmit;
  final String? message;
  final bool isError;
  final bool enabled;
  final Widget? footer;

  @override
  State<PinPad> createState() => PinPadState();
}

class PinPadState extends State<PinPad> {
  String _pin = '';

  /// Стереть введённое (после неверного PIN-кода или несовпадения).
  void clear() => setState(() => _pin = '');

  void _digit(String d) {
    if (_pin.length >= SecuritySettings.maxPinLength) return;
    setState(() => _pin += d);
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _submit() {
    final pin = _pin;
    widget.onSubmit(pin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canSubmit =
        widget.enabled && _pin.length >= SecuritySettings.minPinLength;

    Widget key(Widget child, VoidCallback? onTap, {String? label}) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          width: 72,
          height: 72,
          child: Semantics(
            label: label,
            button: true,
            child: TextButton(
              style: TextButton.styleFrom(shape: const CircleBorder()),
              onPressed: widget.enabled ? onTap : null,
              child: child,
            ),
          ),
        ),
      );
    }

    Widget digit(String d) =>
        key(Text(d, style: theme.textTheme.headlineSmall), () => _digit(d));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 16,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _pin.length; i++)
                Container(
                  key: ValueKey('pin-dot-$i'),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: widget.message == null
              ? null
              : Text(
                  widget.message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: widget.isError ? theme.colorScheme.error : null,
                  ),
                ),
        ),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: row.map(digit).toList(),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            key(
              const Icon(Icons.backspace_outlined),
              _backspace,
              label: l10n.pinDelete,
            ),
            digit('0'),
            key(
              Icon(
                Icons.check_circle,
                color: canSubmit ? theme.colorScheme.primary : null,
              ),
              canSubmit ? _submit : null,
              label: l10n.pinSubmit,
            ),
          ],
        ),
        if (widget.footer != null) ...[
          const SizedBox(height: 8),
          widget.footer!,
        ],
      ],
    );
  }
}
