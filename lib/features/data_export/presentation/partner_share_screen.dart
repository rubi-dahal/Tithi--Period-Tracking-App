import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/data_export/domain/partner_share.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/data_export/presentation/export_widgets.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// At most this many symptoms go into a message, so the QR code stays easy
/// to scan.
const int maxSharedSymptoms = 8;

String partnerFieldLabel(AppLocalizations l10n, PartnerField f) => switch (f) {
  PartnerField.nextPeriod => l10n.partnerFieldNextPeriod,
  PartnerField.periodNow => l10n.partnerFieldPeriodNow,
  PartnerField.phase => l10n.partnerFieldPhase,
  PartnerField.fertileWindow => l10n.partnerFieldFertile,
  PartnerField.mood => l10n.partnerFieldMood,
  PartnerField.symptoms => l10n.partnerFieldSymptoms,
};

/// The message a partner sees: a heading, then one line per picked field,
/// in a fixed order. Fields that were not picked add nothing.
String partnerMessage(
  AppLocalizations l10n,
  PartnerShare share,
  String Function(LocalDate) date,
) {
  final lines = <String>[l10n.partnerHeader(date(share.date))];
  for (final field in PartnerField.values) {
    if (!share.fields.contains(field)) continue;
    lines.add(switch (field) {
      PartnerField.nextPeriod =>
        share.nextPeriod == null
            ? l10n.partnerNextPeriodUnknown
            : l10n.partnerNextPeriod(
                date(share.nextPeriod!.start),
                date(share.nextPeriod!.end),
              ),
      PartnerField.periodNow =>
        share.periodDay == null
            ? l10n.partnerPeriodOff
            : l10n.partnerPeriodOn(share.periodDay!),
      PartnerField.phase =>
        share.phase == null
            ? l10n.partnerPhaseUnknown
            : l10n.partnerPhase(l10n.phase(share.phase!)),
      PartnerField.fertileWindow =>
        share.fertileWindow == null
            ? l10n.partnerFertileUnknown
            : l10n.partnerFertile(
                date(share.fertileWindow!.start),
                date(share.fertileWindow!.end),
              ),
      PartnerField.mood => l10n.partnerMood(
        share.mood == null ? l10n.partnerNotLogged : l10n.mood(share.mood!),
        share.energy == null
            ? l10n.partnerNotLogged
            : l10n.energy(share.energy!),
      ),
      PartnerField.symptoms =>
        share.symptoms == null || share.symptoms!.isEmpty
            ? l10n.partnerNoSymptoms
            : l10n.partnerSymptoms(
                [
                  for (final s in share.symptoms!.take(maxSharedSymptoms))
                    l10n.symptom(s),
                ].join(', '),
              ),
    });
  }
  return lines.join('\n');
}

/// Lets the user pick a few details and show them as a QR code or send them
/// as a message. Nothing is picked until the user picks it, apart from the
/// two least personal details.
class PartnerShareScreen extends ConsumerStatefulWidget {
  const PartnerShareScreen({super.key});

  static const Set<PartnerField> defaultFields = {
    PartnerField.nextPeriod,
    PartnerField.phase,
  };

  @override
  ConsumerState<PartnerShareScreen> createState() => _PartnerShareScreenState();
}

class _PartnerShareScreenState extends ConsumerState<PartnerShareScreen> {
  final Set<PartnerField> _fields = {...PartnerShareScreen.defaultFields};

  Future<void> _send(String message) async {
    try {
      await ref.read(fileGatewayProvider).shareText(message);
    } on Object catch (e) {
      debugPrint('Tithi: could not share text: ${e.runtimeType}');
      if (mounted) showMessage(context, context.l10n.exportFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final snapshot = ref.watch(cycleSnapshotProvider).value;
    final todayLog = ref.watch(todayLogProvider).value;
    final logged = ref.watch(symptomLogsForDayProvider(today)).value;
    final types = ref.watch(symptomTypesProvider).value;
    final ready = snapshot != null && logged != null && types != null;

    String? message;
    if (ready && _fields.isNotEmpty) {
      final byId = {for (final t in types) t.id: t};
      final share = PartnerShare.build(
        fields: _fields,
        snapshot: snapshot,
        todayLog: todayLog,
        todaySymptoms: <SymptomType>[
          for (final s in logged)
            if (byId[s.symptomTypeId] != null) byId[s.symptomTypeId]!,
        ],
      );
      message = partnerMessage(l10n, share, context.shortDate);
    }

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.partnerTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.partnerIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text(l10n.partnerFields, style: theme.textTheme.titleSmall),
          for (final f in PartnerField.values)
            CheckboxListTile(
              key: Key('partner_${f.name}'),
              contentPadding: EdgeInsets.zero,
              title: Text(partnerFieldLabel(l10n, f)),
              value: _fields.contains(f),
              onChanged: (on) => setState(
                () => on == true ? _fields.add(f) : _fields.remove(f),
              ),
            ),
          const SizedBox(height: 16),
          Text(l10n.partnerPreview, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (!ready)
            const Center(child: CircularProgressIndicator())
          else if (message == null)
            Text(l10n.partnerNothing, key: const Key('partnerNothing'))
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  message,
                  key: const Key('partnerPreview'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Semantics(
                label: l10n.partnerQrHint,
                image: true,
                child: Container(
                  // A QR code needs dark modules on a light background to
                  // scan, whatever the app theme.
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(
                    key: const Key('partnerQr'),
                    data: message,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(l10n.partnerQrHint, style: theme.textTheme.bodySmall),
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton.icon(
                key: const Key('partnerSend'),
                onPressed: () => _send(message!),
                icon: const Icon(Icons.send_outlined),
                label: Text(l10n.partnerSend),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
