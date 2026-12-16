import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/features/security/domain/pin_policy.dart';

/// A number pad for entering a PIN. Digits are shown only as dots, the
/// system keyboard is never used (so no keyboard app can learn the PIN), and
/// every key has a TalkBack label.
class PinPad extends StatefulWidget {
  const PinPad({
    required this.title,
    required this.actionLabel,
    required this.onSubmit,
    this.message,
    this.isError = false,
    this.enabled = true,
    this.footer,
    super.key,
  });

  final String title;

  /// Shown under the dots: a hint, or an error when [isError].
  final String? message;
  final bool isError;
  final String actionLabel;
  final bool enabled;

  /// Called with the PIN when the action key is pressed; the pad clears.
  final ValueChanged<String> onSubmit;
  final Widget? footer;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _add(String digit) {
    if (_pin.length >= PinPolicy.maxLength) return;
    setState(() => _pin += digit);
  }

  void _back() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _submit() {
    final pin = _pin;
    setState(() => _pin = '');
    widget.onSubmit(pin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSubmit = widget.enabled && _pin.length >= PinPolicy.minLength;

    Widget key(String digit) => _Key(
      key: Key('pin_$digit'),
      onPressed: widget.enabled ? () => _add(digit) : null,
      child: Text(digit, style: theme.textTheme.headlineSmall),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          label: l10n.pinEntered(_pin.length),
          child: ExcludeSemantics(
            child: SizedBox(
              height: 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < PinPolicy.maxLength; i++)
                    if (i < _pin.length || i < PinPolicy.minLength)
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _pin.length ? scheme.primary : null,
                          border: Border.all(color: scheme.outline, width: 2),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: widget.message == null
              ? null
              : Semantics(
                  liveRegion: true,
                  child: Text(
                    widget.message!,
                    key: const Key('pinMessage'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: widget.isError ? scheme.error : null,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [for (final d in row) key(d)],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Key(
              key: const Key('pinBackspace'),
              onPressed: widget.enabled && _pin.isNotEmpty ? _back : null,
              child: Icon(
                Icons.backspace_outlined,
                semanticLabel: l10n.pinBackspace,
              ),
            ),
            key('0'),
            _Key(
              key: const Key('pinSubmit'),
              onPressed: canSubmit ? _submit : null,
              child: Icon(
                Icons.arrow_forward,
                semanticLabel: widget.actionLabel,
              ),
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

class _Key extends StatelessWidget {
  const _Key({required this.child, required this.onPressed, super.key});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(6),
    child: SizedBox.square(
      dimension: 72,
      child: TextButton(
        style: TextButton.styleFrom(shape: const CircleBorder()),
        onPressed: onPressed,
        child: child,
      ),
    ),
  );
}
