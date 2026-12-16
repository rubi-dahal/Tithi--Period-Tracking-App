import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/security/domain/pin_policy.dart';
import 'package:tithi/features/security/presentation/pin_pad.dart';

/// Asks for a new PIN twice and saves it. Returns true once saved.
Future<bool> choosePin(BuildContext context) async =>
    await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const PinSetupPage())) ??
    false;

/// Asks for the current PIN. Returns true when it was right.
Future<bool> confirmPin(BuildContext context) async =>
    await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const PinCheckPage())) ??
    false;

class PinSetupPage extends ConsumerStatefulWidget {
  const PinSetupPage({super.key});

  @override
  ConsumerState<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends ConsumerState<PinSetupPage> {
  String? _first;
  String? _error;
  bool _saving = false;

  Future<void> _submit(String pin) async {
    final l10n = context.l10n;
    if (!PinPolicy.isValid(pin)) {
      setState(() => _error = l10n.pinTooShort(PinPolicy.minLength));
      return;
    }
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      return;
    }
    if (pin != _first) {
      setState(() {
        _first = null;
        _error = l10n.pinMismatch;
      });
      return;
    }
    setState(() => _saving = true);
    await ref.read(lockStoreProvider).setPin(pin);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final confirming = _first != null;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.lockTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: PinPad(
              key: ValueKey(confirming),
              title: confirming ? l10n.pinConfirmTitle : l10n.pinNewTitle,
              actionLabel: confirming ? l10n.actionDone : l10n.pinNext,
              message:
                  _error ??
                  l10n.pinNewHint(PinPolicy.minLength, PinPolicy.maxLength),
              isError: _error != null,
              enabled: !_saving,
              onSubmit: _submit,
            ),
          ),
        ),
      ),
    );
  }
}

class PinCheckPage extends ConsumerStatefulWidget {
  const PinCheckPage({super.key});

  @override
  ConsumerState<PinCheckPage> createState() => _PinCheckPageState();
}

class _PinCheckPageState extends ConsumerState<PinCheckPage> {
  String? _error;
  bool _checking = false;

  Future<void> _submit(String pin) async {
    setState(() => _checking = true);
    final result = await ref.read(lockStoreProvider).check(pin);
    if (!mounted) return;
    final l10n = context.l10n;
    String blocked(DateTime until) =>
        l10n.pinBlocked(DateFormat.jm(l10n.localeName).format(until));
    switch (result) {
      case PinCorrect():
        Navigator.pop(context, true);
        return;
      case PinWrong(:final blockedUntil):
        _error = blockedUntil == null ? l10n.pinWrong : blocked(blockedUntil);
      case PinBlocked(:final until):
        _error = blocked(until);
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.lockTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: PinPad(
              title: l10n.pinEnterTitle,
              actionLabel: l10n.actionDone,
              message: _error,
              isError: _error != null,
              enabled: !_checking,
              onSubmit: _submit,
            ),
          ),
        ),
      ),
    );
  }
}
