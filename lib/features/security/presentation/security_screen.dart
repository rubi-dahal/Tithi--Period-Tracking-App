import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/presentation/delete_all.dart';
import 'package:tithi/features/security/presentation/pin_pages.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

String autoLockLabel(AppLocalizations l10n, int seconds) =>
    seconds == 0 ? l10n.lockAutoNow : l10n.lockAutoMinutes(seconds ~/ 60);

/// Settings → Privacy and security: the app lock, hiding the app in recent
/// apps, the discreet icon, what Tithi stores, and delete all data.
class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});

  @override
  ConsumerState<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends ConsumerState<SecurityScreen> {
  bool? _biometricAvailable;

  @override
  void initState() {
    super.initState();
    ref.read(biometricGatewayProvider).isAvailable().then((available) {
      if (mounted) setState(() => _biometricAvailable = available);
    });
  }

  Future<void> _save(AppSettings settings) =>
      ref.read(settingsRepositoryProvider).save(settings);

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _setLock(AppSettings settings, LockType type) async {
    final l10n = context.l10n;
    final current = settings.lockType;
    if (type == current) return;
    final store = ref.read(lockStoreProvider);
    if (current == LockType.none) {
      // Turning the lock on: choose a PIN first.
      if (!await choosePin(context)) return;
    } else if (!await confirmPin(context)) {
      // Any change to an existing lock needs the current PIN.
      return;
    }
    if (type == LockType.biometric) {
      final reason = l10n.lockBiometricReason;
      final ok = await ref
          .read(appLockProvider.notifier)
          .whileAway(
            () => ref.read(biometricGatewayProvider).authenticate(reason),
          );
      if (!ok) {
        // Keep a PIN lock if one was just set up.
        if (current == LockType.none) {
          await _save(settings.copyWith(lockType: LockType.pin));
          if (mounted) _say(l10n.lockOnDone);
        }
        return;
      }
    }
    if (type == LockType.none) await store.clear();
    await _save(settings.copyWith(lockType: type));
    if (mounted) {
      _say(type == LockType.none ? l10n.lockOffDone : l10n.lockOnDone);
    }
  }

  Future<void> _changePin() async {
    if (!await confirmPin(context) || !mounted) return;
    if (await choosePin(context) && mounted) _say(context.l10n.lockPinChanged);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final lockOn = settings.lockType != LockType.none;
    final biometric = _biometricAvailable ?? false;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.settingsSecurity)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Semantics(
            header: true,
            child: Text(l10n.lockTitle, style: text.titleMedium),
          ),
          const SizedBox(height: 4),
          Text(l10n.lockHint, style: text.bodySmall),
          RadioGroup<LockType>(
            groupValue: settings.lockType,
            onChanged: (t) => t == null ? null : _setLock(settings, t),
            child: Column(
              children: [
                for (final (type, label) in [
                  (LockType.none, l10n.lockOff),
                  (LockType.pin, l10n.lockPin),
                  (LockType.biometric, l10n.lockBiometric),
                ])
                  RadioListTile<LockType>(
                    key: Key('lock_${type.name}'),
                    contentPadding: EdgeInsets.zero,
                    value: type,
                    enabled: type != LockType.biometric || biometric,
                    title: Text(label),
                    subtitle:
                        type == LockType.biometric &&
                            _biometricAvailable == false
                        ? Text(l10n.lockBiometricUnavailable)
                        : null,
                  ),
              ],
            ),
          ),
          if (lockOn) ...[
            ListTile(
              key: const Key('lockChangePin'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.password),
              title: Text(l10n.lockChangePin),
              onTap: _changePin,
            ),
            const SizedBox(height: 8),
            Text(l10n.lockAutoLock, style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final seconds in AppSettings.autoLockChoices)
                  ChoiceChip(
                    key: Key('autoLock_$seconds'),
                    label: Text(autoLockLabel(l10n, seconds)),
                    selected: settings.autoLockSeconds == seconds,
                    onSelected: (_) =>
                        _save(settings.copyWith(autoLockSeconds: seconds)),
                  ),
              ],
            ),
          ],
          const Divider(height: 32),
          TithiSwitchTile(
            key: const Key('hideInRecents'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.recentsTitle),
            subtitle: Text(lockOn ? l10n.recentsForced : l10n.recentsHint),
            value: lockOn || settings.hideInRecents,
            onChanged: lockOn
                ? null
                : (on) => _save(settings.copyWith(hideInRecents: on)),
          ),
          TithiSwitchTile(
            key: const Key('discreetIcon'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.discreetIconTitle),
            subtitle: Text(l10n.discreetIconHint),
            value: settings.discreetIcon,
            onChanged: (on) => _save(settings.copyWith(discreetIcon: on)),
          ),
          const Divider(height: 32),
          ListTile(
            key: const Key('openPrivacy'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.shield_outlined),
            title: Text(l10n.privacyTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.privacy),
          ),
          ListTile(
            key: const Key('deleteAll'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.delete_forever_outlined,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              l10n.deleteTitle,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            subtitle: Text(l10n.deleteHint),
            onTap: () => confirmAndDeleteAll(
              context,
              ref,
              onBackupFirst: () => context.push(Routes.backup),
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings → Privacy and security → Privacy: what Tithi keeps and where,
/// what it never does, its permissions, and the medical disclaimer.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget section(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleMedium),
                ),
                const SizedBox(height: 4),
                Text(body, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.privacyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          section(
            Icons.phone_android,
            l10n.privacyStoredTitle,
            l10n.privacyStored,
          ),
          section(Icons.block, l10n.privacyNeverTitle, l10n.privacyNever),
          section(
            Icons.verified_user_outlined,
            l10n.privacyPermissionsTitle,
            l10n.privacyPermissions,
          ),
          section(
            Icons.description_outlined,
            l10n.privacyFilesTitle,
            l10n.privacyFiles,
          ),
          section(
            Icons.health_and_safety_outlined,
            l10n.settingsDisclaimerTitle,
            l10n.settingsDisclaimerBody,
          ),
        ],
      ),
    );
  }
}
