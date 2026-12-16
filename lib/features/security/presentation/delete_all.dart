import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/app_environment.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/features/home_widget/widget_providers.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/data/data_wiper.dart';

final dataWiperProvider = Provider<DataWiper>(
  (ref) => DataWiper(
    db: ref.watch(appDatabaseProvider),
    environment: ref.watch(appEnvironmentProvider),
    notifications: ref.watch(notificationGatewayProvider),
    widgets: ref.watch(homeWidgetGatewayProvider),
    privacy: ref.watch(privacyPlatformProvider),
  ),
);

/// Asks twice (the second time with an "I understand" box), then deletes
/// everything and starts the app again from onboarding. [onBackupFirst],
/// if given, adds a "Make a backup first" button.
Future<void> confirmAndDeleteAll(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onBackupFirst,
}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => _DeleteDialog(onBackupFirst: onBackupFirst),
  );
  if (confirmed != true || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        key: const Key('deleteWorking'),
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.deleteWorking)),
          ],
        ),
      ),
    ),
  );
  final environment = ref.read(appEnvironmentProvider);
  final failed = await ref.read(dataWiperProvider).wipe();
  if (failed.isEmpty) {
    // A new database, new keys, onboarding: this replaces the whole app.
    await environment.restart();
    return;
  }
  if (!context.mounted) return;
  Navigator.of(context).pop();
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(l10n.deleteFailed(failed.join(', '))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionDone),
        ),
      ],
    ),
  );
  // The database may be closed now: start again either way.
  await environment.restart();
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({this.onBackupFirst});

  final VoidCallback? onBackupFirst;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final backup = widget.onBackupFirst;
    return AlertDialog(
      key: const Key('deleteDialog'),
      title: Text(l10n.deleteTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteBody),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('deleteUnderstand'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.deleteConfirm),
              value: _understood,
              onChanged: (v) => setState(() => _understood = v ?? false),
            ),
          ],
        ),
      ),
      actions: [
        if (backup != null)
          TextButton(
            key: const Key('deleteBackupFirst'),
            onPressed: () {
              Navigator.pop(context, false);
              backup();
            },
            child: Text(l10n.deleteBackupFirst),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('deleteEverything'),
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _understood ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.deleteButton),
        ),
      ],
    );
  }
}
