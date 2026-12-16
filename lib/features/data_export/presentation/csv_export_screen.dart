import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/data_export/domain/csv_exporter.dart';
import 'package:tithi/features/data_export/domain/doctor_report.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/data_export/presentation/export_widgets.dart';

/// Exports every logged day to a CSV file.
class CsvExportScreen extends ConsumerStatefulWidget {
  const CsvExportScreen({super.key});

  @override
  ConsumerState<CsvExportScreen> createState() => _CsvExportScreenState();
}

class _CsvExportScreenState extends ConsumerState<CsvExportScreen> {
  ReportRange _range = ReportRange.all;
  bool _busy = false;

  Future<void> _export({required bool share}) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final (from, to) = await resolveRange(ref, _range);
      final data = await ref.read(exportDataLoaderProvider).load(from, to);
      final csv = CsvExporter.build(data);
      if (!mounted) return;
      // Only the header row: nothing to export.
      if ('\n'.allMatches(csv).length <= 1) {
        showMessage(context, l10n.exportNothing);
        return;
      }
      await deliverFile(
        context,
        ref.read(fileGatewayProvider),
        share: share,
        fileName: CsvExporter.fileName(to),
        bytes: CsvExporter.encode(data),
        mimeType: CsvExporter.mimeType,
      );
    } on Object catch (e) {
      debugPrint('Tithi: could not export CSV: ${e.runtimeType}');
      if (mounted) showMessage(context, l10n.exportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.csvTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.csvIntro, style: text.bodyMedium),
          const SizedBox(height: 16),
          RangeChips(
            value: _range,
            onChanged: (r) => setState(() => _range = r),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.csvWarning, style: text.bodySmall)),
            ],
          ),
          const SizedBox(height: 16),
          SaveShareButtons(
            busy: _busy,
            onSave: () => _export(share: false),
            onShare: () => _export(share: true),
          ),
        ],
      ),
    );
  }
}
