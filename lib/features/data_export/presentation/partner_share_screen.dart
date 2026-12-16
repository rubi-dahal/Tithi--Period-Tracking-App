import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/data_export/domain/partner_share.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/data_export/presentation/export_widgets.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// At most this many symptoms go into a message, so the QR code stays easy
/// to scan.
const int maxSharedSymptoms = 8;

/// The card image is drawn at this many pixels per logical pixel, sharp on
/// any phone.
const double partnerImagePixelRatio = 3;

String partnerFieldLabel(AppLocalizations l10n, PartnerField f) => switch (f) {
  PartnerField.nextPeriod => l10n.partnerFieldNextPeriod,
  PartnerField.periodNow => l10n.partnerFieldPeriodNow,
  PartnerField.phase => l10n.partnerFieldPhase,
  PartnerField.fertileWindow => l10n.partnerFieldFertile,
  PartnerField.mood => l10n.partnerFieldMood,
  PartnerField.symptoms => l10n.partnerFieldSymptoms,
};

/// The phase in neutral words: how the week feels, not what it is.
String neutralPhase(AppLocalizations l10n, CyclePhase p) => switch (p) {
  CyclePhase.menstrual => l10n.partnerNeutralRest,
  CyclePhase.follicular => l10n.partnerNeutralBuilding,
  CyclePhase.ovulatory => l10n.partnerNeutralHigh,
  CyclePhase.luteal => l10n.partnerNeutralWinding,
};

/// What a partner sees, line by line: a heading, one line per picked field
/// in a fixed order, then the "how to support" line if chosen. Fields that
/// were not picked add nothing.
List<String> partnerLines(
  AppLocalizations l10n,
  PartnerShare share,
  String Function(LocalDate) date,
) {
  final day = date(share.date);
  final neutral = share.neutral;
  final name = share.name;
  final lines = <String>[
    if (name == null)
      neutral ? l10n.partnerHeaderNeutral(day) : l10n.partnerHeader(day)
    else
      neutral
          ? l10n.partnerHeaderNeutralNamed(name, day)
          : l10n.partnerHeaderNamed(name, day),
  ];
  for (final field in PartnerField.values) {
    if (!share.fields.contains(field)) continue;
    lines.add(switch (field) {
      PartnerField.nextPeriod => _nextPeriod(l10n, share, date),
      PartnerField.periodNow => _periodNow(l10n, share),
      PartnerField.phase => _phase(l10n, share),
      // Never picked with neutral wording (see notInNeutralWording).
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
      PartnerField.symptoms => _symptoms(l10n, share),
    });
  }
  if (share.supportLine) lines.add(l10n.partnerSupport);
  return lines;
}

String _nextPeriod(
  AppLocalizations l10n,
  PartnerShare share,
  String Function(LocalDate) date,
) {
  final range = share.nextPeriod;
  if (range == null) {
    return share.neutral
        ? l10n.partnerNeutralNextUnknown
        : l10n.partnerNextPeriodUnknown;
  }
  return share.neutral
      ? l10n.partnerNeutralNext(date(range.start), date(range.end))
      : l10n.partnerNextPeriod(date(range.start), date(range.end));
}

String _periodNow(AppLocalizations l10n, PartnerShare share) {
  final day = share.periodDay;
  if (day == null) {
    return share.neutral ? l10n.partnerNeutralOff : l10n.partnerPeriodOff;
  }
  return share.neutral ? l10n.partnerNeutralOn(day) : l10n.partnerPeriodOn(day);
}

String _phase(AppLocalizations l10n, PartnerShare share) {
  final phase = share.phase;
  if (phase == null) {
    return share.neutral
        ? l10n.partnerNeutralPhaseUnknown
        : l10n.partnerPhaseUnknown;
  }
  return share.neutral
      ? l10n.partnerNeutralPhase(neutralPhase(l10n, phase))
      : l10n.partnerPhase(l10n.phase(phase));
}

String _symptoms(AppLocalizations l10n, PartnerShare share) {
  final list = share.symptoms ?? const <SymptomType>[];
  if (list.isEmpty) {
    return share.neutral ? l10n.partnerNeutralFine : l10n.partnerNoSymptoms;
  }
  if (share.neutral) return l10n.partnerNeutralUnwell;
  return l10n.partnerSymptoms(
    [for (final s in list.take(maxSharedSymptoms)) l10n.symptom(s)].join(', '),
  );
}

/// The message as one text, for the share sheet and the QR code.
String partnerMessage(
  AppLocalizations l10n,
  PartnerShare share,
  String Function(LocalDate) date,
) => partnerLines(l10n, share, date).join('\n');

/// The summary card: the heading, the picked lines and, if chosen, the
/// support line set apart. Shown as the preview and shared as an image.
class PartnerCard extends StatelessWidget {
  const PartnerCard({
    required this.lines,
    required this.supportLine,
    super.key,
  });

  /// From [partnerLines]: the heading first, the support line last if
  /// [supportLine].
  final List<String> lines;
  final bool supportLine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = supportLine
        ? lines.sublist(1, lines.length - 1)
        : lines.sublist(1);
    return Semantics(
      container: true,
      label: context.l10n.partnerCardLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lines.first,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              for (final line in body)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(line, style: theme.textTheme.bodyLarge),
                ),
              if (supportLine) ...[
                const SizedBox(height: 4),
                DecoratedBox(
                  key: const Key('partnerSupportLine'),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.volunteer_activism_outlined,
                          size: 20,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            lines.last,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws what is inside the [RepaintBoundary] with [key] as a PNG, or null
/// if it is not on screen.
Future<Uint8List?> capturePng(GlobalKey key) async {
  final boundary = key.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) return null;
  final image = await boundary.toImage(pixelRatio: partnerImagePixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Lets the user pick a few details and send them as a message, an image
/// or a QR code. Nothing is picked until the user picks it; the name and
/// the support line are off too. Neutral wording starts on when discreet
/// mode is on.
class PartnerShareScreen extends ConsumerStatefulWidget {
  const PartnerShareScreen({super.key});

  static const Set<PartnerField> defaultFields = {};

  @override
  ConsumerState<PartnerShareScreen> createState() => _PartnerShareScreenState();
}

class _PartnerShareScreenState extends ConsumerState<PartnerShareScreen> {
  final Set<PartnerField> _fields = {...PartnerShareScreen.defaultFields};
  final _cardKey = GlobalKey();

  /// Null until settings load; then starts as the discreet-mode setting.
  bool? _neutral;
  bool _includeName = false;
  bool _support = false;
  bool _busy = false;

  Future<void> _send(String message) async {
    try {
      await ref.read(fileGatewayProvider).shareText(message);
    } on Object catch (e) {
      debugPrint('Tithi: could not share text: ${e.runtimeType}');
      if (mounted) showMessage(context, context.l10n.exportFailed);
    }
  }

  Future<void> _shareImage({required bool neutral}) async {
    setState(() => _busy = true);
    try {
      final bytes = await capturePng(_cardKey);
      if (bytes == null) throw StateError('card not on screen');
      await ref
          .read(fileGatewayProvider)
          .shareFile(
            // A neutral file name too, when the wording is neutral.
            fileName: neutral ? 'update.png' : 'tithi-update.png',
            bytes: bytes,
            mimeType: 'image/png',
          );
    } on Object catch (e) {
      debugPrint('Tithi: could not share the card: ${e.runtimeType}');
      if (mounted) showMessage(context, context.l10n.exportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final settings = ref.watch(settingsProvider).value;
    final snapshot = ref.watch(cycleSnapshotProvider).value;
    final todayLog = ref.watch(todayLogProvider).value;
    final logged = ref.watch(symptomLogsForDayProvider(today)).value;
    final types = ref.watch(symptomTypesProvider).value;
    final ready =
        settings != null && snapshot != null && logged != null && types != null;
    if (settings != null) _neutral ??= settings.discreetMode;
    final neutral = _neutral ?? false;
    final name = settings?.userName;
    final includeName = _includeName && name != null;

    PartnerShare? share;
    if (ready && _fields.isNotEmpty) {
      final byId = {for (final t in types) t.id: t};
      share = PartnerShare.build(
        fields: _fields,
        snapshot: snapshot,
        todayLog: todayLog,
        todaySymptoms: <SymptomType>[
          for (final s in logged)
            if (byId[s.symptomTypeId] != null) byId[s.symptomTypeId]!,
        ],
        neutral: neutral,
        supportLine: _support,
        name: includeName ? name : null,
      );
      if (share.isEmpty) share = null;
    }
    final lines = share == null
        ? null
        : partnerLines(l10n, share, context.shortDate);
    final message = lines?.join('\n');

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.partnerTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.partnerIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text(l10n.partnerFields, style: theme.textTheme.titleSmall),
          for (final f in PartnerField.values)
            if (neutral && notInNeutralWording.contains(f))
              CheckboxListTile(
                key: Key('partner_${f.name}'),
                contentPadding: EdgeInsets.zero,
                title: Text(partnerFieldLabel(l10n, f)),
                subtitle: Text(l10n.partnerFertileNeutral),
                value: false,
                onChanged: null,
              )
            else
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
          Text(l10n.partnerOptions, style: theme.textTheme.titleSmall),
          TithiSwitchTile(
            key: const Key('partnerNeutral'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.partnerNeutral),
            subtitle: Text(l10n.partnerNeutralHint),
            value: neutral,
            onChanged: settings == null
                ? null
                : (on) => setState(() => _neutral = on),
          ),
          TithiSwitchTile(
            key: const Key('partnerName'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.partnerIncludeName),
            subtitle: Text(
              name == null
                  ? l10n.partnerNoName
                  : l10n.partnerIncludeNameHint(name),
            ),
            value: includeName,
            onChanged: name == null
                ? null
                : (on) => setState(() => _includeName = on),
          ),
          TithiSwitchTile(
            key: const Key('partnerSupport'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.partnerSupportSwitch),
            subtitle: Text(l10n.partnerSupportSwitchHint),
            value: _support,
            onChanged: (on) => setState(() => _support = on),
          ),
          const SizedBox(height: 16),
          Text(l10n.partnerPreview, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (!ready)
            const Center(child: CircularProgressIndicator())
          else if (lines == null || message == null)
            Text(l10n.partnerNothing, key: const Key('partnerNothing'))
          else ...[
            RepaintBoundary(
              key: _cardKey,
              child: PartnerCard(
                key: const Key('partnerPreview'),
                lines: lines,
                supportLine: _support,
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
                  color: TithiTokens.qrBackground,
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(
                    key: const Key('partnerQr'),
                    data: message,
                    size: 220,
                    backgroundColor: TithiTokens.qrBackground,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: TithiTokens.qrForeground,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: TithiTokens.qrForeground,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(l10n.partnerQrHint, style: theme.textTheme.bodySmall),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  key: const Key('partnerSend'),
                  onPressed: () => _send(message),
                  icon: const Icon(Icons.send_outlined),
                  label: Text(l10n.partnerSend),
                ),
                OutlinedButton.icon(
                  key: const Key('partnerShareImage'),
                  onPressed: _busy ? null : () => _shareImage(neutral: neutral),
                  icon: const Icon(Icons.image_outlined),
                  label: Text(l10n.partnerShareImage),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
