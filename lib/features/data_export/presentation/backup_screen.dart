import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/data_export/data/backup_service.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/data_export/presentation/export_widgets.dart';

String backupErrorText(AppLocalizations l10n, BackupError e) => switch (e) {
  BackupError.notABackup => l10n.backupErrNotABackup,
  BackupError.newerFormat || BackupError.newerApp => l10n.backupErrNewer,
  BackupError.damaged => l10n.backupErrDamaged,
  BackupError.wrongPasswordOrDamaged => l10n.backupErrPassword,
  BackupError.restoreFailed => l10n.backupErrRestore,
};

/// Makes an encrypted backup file, or restores one.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _restorePassword = TextEditingController();
  bool _tried = false;
  bool _creating = false;
  bool _restoring = false;
  PickedFile? _file;
  String? _restoreError;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _restorePassword.dispose();
    super.dispose();
  }

  String? _passwordError(AppLocalizations l10n) {
    if (!_tried) return null;
    if (_password.text.length < BackupCodec.minPasswordLength) {
      return l10n.backupPasswordShort(BackupCodec.minPasswordLength);
    }
    return null;
  }

  String? _confirmError(AppLocalizations l10n) {
    if (!_tried || _passwordError(l10n) != null) return null;
    return _confirm.text == _password.text ? null : l10n.backupPasswordMismatch;
  }

  Future<void> _create({required bool share}) async {
    final l10n = context.l10n;
    setState(() => _tried = true);
    if (_passwordError(l10n) != null || _confirmError(l10n) != null) return;
    setState(() => _creating = true);
    try {
      final bytes = await ref
          .read(backupServiceProvider)
          .create(_password.text);
      if (!mounted) return;
      final done = await deliverFile(
        context,
        ref.read(fileGatewayProvider),
        share: share,
        fileName: BackupService.fileName(ref.read(todayProvider)),
        bytes: bytes,
        mimeType: BackupService.mimeType,
        savedMessage: l10n.backupSaved,
      );
      if (done && mounted) {
        _password.clear();
        _confirm.clear();
        setState(() => _tried = false);
      }
    } on Object catch (e) {
      debugPrint('Tithi: could not make a backup: ${e.runtimeType}');
      if (mounted) showMessage(context, l10n.exportFailed);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _choose() async {
    final l10n = context.l10n;
    try {
      final file = await ref.read(fileGatewayProvider).pick();
      if (file != null && mounted) {
        setState(() {
          _file = file;
          _restoreError = null;
        });
      }
    } on Object catch (e) {
      debugPrint('Tithi: could not read the chosen file: ${e.runtimeType}');
      if (mounted) setState(() => _restoreError = l10n.backupErrRead);
    }
  }

  Future<void> _restore() async {
    final l10n = context.l10n;
    final file = _file;
    if (file == null || _restorePassword.text.isEmpty) return;
    setState(() {
      _restoring = true;
      _restoreError = null;
    });
    final service = ref.read(backupServiceProvider);
    try {
      final opened = await service.open(file.bytes, _restorePassword.text);
      if (!mounted) return;
      final summary = opened.summary;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('restoreConfirm'),
          title: Text(l10n.restoreConfirmTitle),
          content: Text(
            l10n.restoreConfirmBody(
              context.longDate(
                LocalDate.fromDateTime(summary.createdAt.toLocal()),
              ),
              summary.periods,
              summary.loggedDays,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const Key('restoreReplace'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.restoreReplace),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await service.restore(opened);
      if (!mounted) return;
      _restorePassword.clear();
      setState(() => _file = null);
      showMessage(context, l10n.restoreDone);
    } on BackupException catch (e) {
      if (mounted) {
        setState(() => _restoreError = backupErrorText(l10n, e.error));
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final file = _file;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.backupIntro, style: text.bodyMedium),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(l10n.backupCreate, style: text.titleMedium),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('backupPassword'),
            controller: _password,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.backupPassword,
              errorText: _passwordError(l10n),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('backupConfirm'),
            controller: _confirm,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.backupConfirm,
              errorText: _confirmError(l10n),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.backupWarning, style: text.bodySmall)),
            ],
          ),
          const SizedBox(height: 12),
          SaveShareButtons(
            busy: _creating,
            saveLabel: l10n.backupSave,
            shareLabel: l10n.backupShare,
            saveKey: const Key('backupSave'),
            shareKey: const Key('backupShare'),
            onSave: () => _create(share: false),
            onShare: () => _create(share: true),
          ),
          const Divider(height: 48),
          Semantics(
            header: true,
            child: Text(l10n.restoreTitle, style: text.titleMedium),
          ),
          const SizedBox(height: 8),
          Text(l10n.restoreBody, style: text.bodyMedium),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('restoreChoose'),
              onPressed: _restoring ? null : _choose,
              icon: const Icon(Icons.folder_open_outlined),
              label: Text(l10n.restoreChoose),
            ),
          ),
          if (file != null) ...[
            const SizedBox(height: 8),
            Text(l10n.restoreChosen(file.name), style: text.bodySmall),
            const SizedBox(height: 8),
            TextField(
              key: const Key('restorePassword'),
              controller: _restorePassword,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l10n.restorePassword),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  key: const Key('restoreOpen'),
                  onPressed: _restoring || _restorePassword.text.isEmpty
                      ? null
                      : _restore,
                  child: Text(l10n.restoreOpen),
                ),
                if (_restoring) Text(l10n.restoreWorking),
              ],
            ),
          ],
          if (_restoreError != null) ...[
            const SizedBox(height: 12),
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _restoreError!,
                  key: const Key('backupError'),
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
