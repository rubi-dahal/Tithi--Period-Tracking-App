import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/security/domain/pin_policy.dart';
import 'package:tithi/features/security/presentation/delete_all.dart';
import 'package:tithi/features/security/presentation/pin_pad.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Wraps the whole app. While locked (or while the lock setting is still
/// loading), the app is kept alive but hidden: not painted, not focusable,
/// not visible to TalkBack, its animations stopped. Only the lock screen
/// is shown. The app's back-button handling is blocked in `TithiApp`.
class LockGate extends ConsumerWidget {
  const LockGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(appLockProvider);
    if (status == LockStatus.unlocked) return child;
    return Stack(
      children: [
        Offstage(
          child: ExcludeSemantics(
            child: ExcludeFocus(
              child: TickerMode(enabled: false, child: child),
            ),
          ),
        ),
        Positioned.fill(
          child: status == LockStatus.checking
              ? ColoredBox(color: Theme.of(context).colorScheme.surface)
              // Its own navigator, so the lock screen can show dialogs
              // without touching the app's navigation underneath.
              : Navigator(
                  key: const Key('lockNavigator'),
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => const LockScreen(),
                  ),
                ),
        ),
      ],
    );
  }
}

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String? _message;
  bool _error = false;
  bool _checking = false;

  bool get _biometric =>
      ref.read(settingsProvider).value?.lockType == LockType.biometric;

  @override
  void initState() {
    super.initState();
    _showBlocked();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _biometric) _useBiometric();
    });
  }

  Future<void> _showBlocked() async {
    final until = await ref.read(lockStoreProvider).blockedUntil();
    if (until != null && mounted) {
      setState(() {
        _message = _blockedText(until);
        _error = true;
      });
    }
  }

  String _blockedText(DateTime until) => context.l10n.pinBlocked(
    DateFormat.jm(context.l10n.localeName).format(until),
  );

  Future<void> _useBiometric() async {
    final lock = ref.read(appLockProvider.notifier);
    final reason = context.l10n.lockBiometricReason;
    final ok = await lock.whileAway(
      () => ref.read(biometricGatewayProvider).authenticate(reason),
    );
    if (ok && mounted) lock.unlock();
  }

  Future<void> _check(String pin) async {
    setState(() => _checking = true);
    final result = await ref.read(lockStoreProvider).check(pin);
    if (!mounted) return;
    final l10n = context.l10n;
    switch (result) {
      case PinCorrect():
        ref.read(appLockProvider.notifier).unlock();
        return;
      case PinWrong(:final failures, :final blockedUntil):
        _message = blockedUntil != null
            ? _blockedText(blockedUntil)
            : failures >= 2
            ? l10n.pinWrongLeft(PinPolicy.freeTries + 1 - failures)
            : l10n.pinWrong;
      case PinBlocked(:final until):
        _message = _blockedText(until);
    }
    setState(() {
      _error = true;
      _checking = false;
    });
  }

  Future<void> _forgot() async {
    final l10n = context.l10n;
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.lockForgotTitle),
        content: Text(l10n.lockForgotBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            key: const Key('lockForgotDelete'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteTitle),
          ),
        ],
      ),
    );
    if (go == true && mounted) await confirmAndDeleteAll(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      key: const Key('lockScreen'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                  semanticLabel: l10n.lockScreenTitle,
                ),
                const SizedBox(height: 16),
                PinPad(
                  title: l10n.pinEnterTitle,
                  actionLabel: l10n.pinUnlock,
                  message: _message,
                  isError: _error,
                  enabled: !_checking,
                  onSubmit: _check,
                  footer: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      if (_biometric)
                        TextButton.icon(
                          key: const Key('lockBiometric'),
                          onPressed: _useBiometric,
                          icon: const Icon(Icons.fingerprint),
                          label: Text(l10n.lockUseBiometric),
                        ),
                      TextButton(
                        key: const Key('lockForgot'),
                        onPressed: _forgot,
                        child: Text(l10n.lockForgot),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
