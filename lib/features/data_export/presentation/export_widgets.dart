import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/data_export/domain/doctor_report.dart';
import 'package:tithi/features/data_export/export_providers.dart';

String rangeLabel(AppLocalizations l10n, ReportRange r) => switch (r) {
  ReportRange.months3 => l10n.rangeMonths3,
  ReportRange.months6 => l10n.rangeMonths6,
  ReportRange.year => l10n.rangeYear,
  ReportRange.all => l10n.rangeAll,
};

/// The first and last day of [range], ending today. "Everything" starts at
/// the first logged day (today when nothing is logged).
Future<(LocalDate, LocalDate)> resolveRange(
  WidgetRef ref,
  ReportRange range,
) async {
  final today = ref.read(todayProvider);
  final days = range.days;
  if (days != null) return (today.addDays(-days + 1), today);
  final first = await ref.read(exportDataLoaderProvider).firstLoggedDay(today);
  return (first ?? today, today);
}

/// Choice chips for the time covered.
class RangeChips extends StatelessWidget {
  const RangeChips({required this.value, required this.onChanged, super.key});

  final ReportRange value;
  final ValueChanged<ReportRange> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.exportRange, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in ReportRange.values)
              ChoiceChip(
                key: Key('range_${r.name}'),
                label: Text(rangeLabel(l10n, r)),
                selected: r == value,
                onSelected: (_) => onChanged(r),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Save to phone" and "Share", disabled while a file is being made.
class SaveShareButtons extends StatelessWidget {
  const SaveShareButtons({
    required this.busy,
    required this.onSave,
    required this.onShare,
    this.saveLabel,
    this.shareLabel,
    this.saveKey = const Key('exportSave'),
    this.shareKey = const Key('exportShare'),
    super.key,
  });

  final bool busy;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final String? saveLabel;
  final String? shareLabel;
  final Key saveKey;
  final Key shareKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          key: saveKey,
          onPressed: busy ? null : onSave,
          icon: const Icon(Icons.save_alt),
          label: Text(saveLabel ?? l10n.exportSave),
        ),
        OutlinedButton.icon(
          key: shareKey,
          onPressed: busy ? null : onShare,
          icon: const Icon(Icons.share_outlined),
          label: Text(shareLabel ?? l10n.exportShare),
        ),
        if (busy)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Text(l10n.exportWorking),
            ],
          ),
      ],
    );
  }
}

/// Saves or shares a made file and tells the user how it went. Returns
/// true when the file was saved or handed to the share sheet.
Future<bool> deliverFile(
  BuildContext context,
  FileGateway files, {
  required bool share,
  required String fileName,
  required Uint8List bytes,
  required String mimeType,
  String? savedMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    if (share) {
      await files.shareFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeType,
      );
      return true;
    }
    final saved = await files.save(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    if (saved) {
      messenger.showSnackBar(
        SnackBar(content: Text(savedMessage ?? l10n.exportSaved)),
      );
    }
    return saved;
  } on Object catch (e) {
    debugPrint('Tithi: could not save or share a file: ${e.runtimeType}');
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    return false;
  }
}

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
