import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/data_export/data/pdf_report_renderer.dart';
import 'package:tithi/features/data_export/domain/doctor_report.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/data_export/presentation/export_widgets.dart';

/// Makes the doctor report PDF.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  /// The report is always in English, the usual language of clinical
  /// notes (and the PDF library cannot shape Devanagari text correctly).
  static const reportLocale = Locale('en');

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  ReportRange _range = ReportRange.months6;
  bool _includeNotes = false;
  bool _includeWeight = false;
  bool _busy = false;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _make({required bool share}) async {
    final l10n = context.l10n;
    final snapshot = ref.read(cycleSnapshotProvider).value;
    if (snapshot == null) return;
    setState(() => _busy = true);
    try {
      final (from, to) = await resolveRange(ref, _range);
      final data = await ref.read(exportDataLoaderProvider).load(from, to);
      final report = DoctorReport.build(
        data,
        snapshot: snapshot,
        preparedOn: ref.read(todayProvider),
        includeNotes: _includeNotes,
        includeWeight:
            _includeWeight &&
            (ref.read(settingsProvider).value?.weightEnabled ?? false),
      );
      if (!mounted) return;
      if (!report.hasAnyData) {
        showMessage(context, l10n.exportNothing);
        return;
      }
      final fonts = await ref.read(reportFontsProvider.future);
      final bytes = await PdfReportRenderer(
        l10n: lookupAppLocalizations(ReportScreen.reportLocale),
        fonts: fonts,
      ).render(report, patientName: _name.text);
      if (!mounted) return;
      await deliverFile(
        context,
        ref.read(fileGatewayProvider),
        share: share,
        fileName: PdfReportRenderer.fileName(to),
        bytes: bytes,
        mimeType: PdfReportRenderer.mimeType,
      );
    } on Object catch (e) {
      debugPrint('Tithi: could not make the report: ${e.runtimeType}');
      if (mounted) showMessage(context, l10n.exportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final ready = ref.watch(cycleSnapshotProvider).value != null;
    final weightOn = ref.watch(settingsProvider).value?.weightEnabled ?? false;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.reportTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.reportIntro, style: text.bodyMedium),
          const SizedBox(height: 16),
          RangeChips(
            value: _range,
            onChanged: (r) => setState(() => _range = r),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('reportName'),
            controller: _name,
            maxLength: 80,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.reportName,
              helperText: l10n.reportNameHint,
            ),
          ),
          TithiSwitchTile(
            key: const Key('reportNotes'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.reportIncludeNotes),
            subtitle: Text(l10n.reportIncludeNotesHint),
            value: _includeNotes,
            onChanged: (on) => setState(() => _includeNotes = on),
          ),
          if (weightOn)
            TithiSwitchTile(
              key: const Key('reportWeight'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.reportIncludeWeight),
              subtitle: Text(l10n.reportIncludeWeightHint),
              value: _includeWeight,
              onChanged: (on) => setState(() => _includeWeight = on),
            ),
          const SizedBox(height: 8),
          Text(l10n.reportLanguage, style: text.bodySmall),
          const SizedBox(height: 16),
          SaveShareButtons(
            busy: _busy || !ready,
            onSave: () => _make(share: false),
            onShare: () => _make(share: true),
          ),
        ],
      ),
    );
  }
}
