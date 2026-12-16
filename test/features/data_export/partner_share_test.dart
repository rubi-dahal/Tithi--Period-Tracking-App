import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/data_export/domain/partner_share.dart';
import 'package:tithi/features/data_export/presentation/partner_share_screen.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

final today = LocalDate(2026, 12, 15);
final l10n = lookupAppLocalizations(const Locale('en'));
String iso(LocalDate d) => d.toIso();

const cramps = SymptomType(
  id: 1,
  code: 'cramps',
  category: SymptomCategory.pain,
);
const custom = SymptomType(
  id: 2,
  code: 'custom_2',
  label: 'Jaw ache',
  category: SymptomCategory.pain,
  isCustom: true,
);

/// Regular 28-day cycles, the last starting [daysAgo] days ago.
PartnerShare shareOf(
  Set<PartnerField> fields, {
  int daysAgo = 2,
  DayLog? log,
  List<SymptomType> symptoms = const [cramps, custom],
}) {
  final last = today.addDays(-daysAgo);
  final snapshot = const CycleEngine().analyze(
    EngineInput(
      cycles: [
        for (var i = 4; i >= 1; i--)
          Cycle(
            startDate: last.addDays(-28 * i),
            periodEndDate: last.addDays(-28 * i + 4),
          ),
        Cycle(startDate: last),
      ],
      today: today,
    ),
  );
  return PartnerShare.build(
    fields: fields,
    snapshot: snapshot,
    todayLog:
        log ?? DayLog(date: today, mood: 4, energy: 2, flow: FlowLevel.medium),
    todaySymptoms: symptoms,
  );
}

/// Text that only the line for each field contains.
final markers = <PartnerField, String>{
  PartnerField.nextPeriod: 'Next period',
  PartnerField.periodNow: 'Period:',
  PartnerField.phase: 'Cycle phase',
  PartnerField.fertileWindow: 'Fertile window',
  PartnerField.mood: 'Today: mood',
  PartnerField.symptoms: 'Symptoms today',
};

void main() {
  test('every combination of fields shares exactly what was picked', () {
    const all = PartnerField.values;
    for (var mask = 0; mask < 1 << all.length; mask++) {
      final picked = {
        for (final (i, f) in all.indexed)
          if (mask & (1 << i) != 0) f,
      };
      final share = shareOf(picked);
      final text = partnerMessage(l10n, share, iso);
      for (final f in all) {
        expect(
          text.contains(markers[f]!),
          picked.contains(f),
          reason: '$picked / ${f.name}',
        );
      }
      // Values of fields not picked are never even read into the share.
      if (!picked.contains(PartnerField.nextPeriod)) {
        expect(share.nextPeriod, isNull);
      }
      if (!picked.contains(PartnerField.fertileWindow)) {
        expect(share.fertileWindow, isNull);
        expect(text, isNot(contains('contraception')));
      }
      if (!picked.contains(PartnerField.phase)) expect(share.phase, isNull);
      if (!picked.contains(PartnerField.periodNow)) {
        expect(share.periodDay, isNull);
      }
      if (!picked.contains(PartnerField.mood)) {
        expect(share.mood, isNull);
        expect(share.energy, isNull);
      }
      if (!picked.contains(PartnerField.symptoms)) {
        expect(share.symptoms, isNull);
        expect(text, isNot(contains('Cramps')));
        expect(text, isNot(contains('Jaw ache')));
      }
      expect(share.isEmpty, picked.isEmpty);
    }
  });

  test('the full message reads naturally', () {
    final text = partnerMessage(
      l10n,
      shareOf(PartnerField.values.toSet()),
      iso,
    );
    expect(text.split('\n'), [
      'From Tithi, 2026-12-15:',
      startsWith('Next period expected 2027-01-'),
      'Period: on now (day 3).',
      'Cycle phase: ${l10n.phaseMenstrual}.',
      allOf(
        startsWith('Fertile window (estimate): 2026-12-'),
        contains('not a method of contraception'),
      ),
      'Today: mood ${l10n.mood(4)}, energy ${l10n.energy(2)}.',
      'Symptoms today: ${l10n.symptom_cramps}, Jaw ache.',
    ]);
  });

  test('picked fields with nothing to say say so', () {
    final text = partnerMessage(
      l10n,
      shareOf(
        {PartnerField.periodNow, PartnerField.mood, PartnerField.symptoms},
        daysAgo: 12,
        log: DayLog(date: today, energy: 3),
        symptoms: const [],
      ),
      iso,
    );
    expect(text, contains(l10n.partnerPeriodOff));
    expect(text, contains('mood ${l10n.partnerNotLogged}'));
    expect(text, contains(l10n.partnerNoSymptoms));
  });

  test('with no history nothing is predicted', () {
    final share = PartnerShare.build(
      fields: PartnerField.values.toSet(),
      snapshot: const CycleEngine().analyze(
        EngineInput(cycles: const [], today: today),
      ),
      todayLog: null,
      todaySymptoms: const [],
    );
    final text = partnerMessage(l10n, share, iso);
    expect(text, contains(l10n.partnerNextPeriodUnknown));
    expect(text, contains(l10n.partnerPhaseUnknown));
    expect(text, contains(l10n.partnerFertileUnknown));
    expect(text, contains(l10n.partnerPeriodOff));
  });

  test('a period with a logged end counts only up to that end', () {
    final last = today.addDays(-3);
    final snapshot = const CycleEngine().analyze(
      EngineInput(
        cycles: [Cycle(startDate: last, periodEndDate: last.addDays(1))],
        today: today,
      ),
    );
    final share = PartnerShare.build(
      fields: {PartnerField.periodNow},
      snapshot: snapshot,
      todayLog: null,
      todaySymptoms: const [],
    );
    expect(share.periodDay, isNull);
  });

  test('at most 8 symptoms are listed', () {
    final many = [
      for (var i = 0; i < 12; i++)
        SymptomType(
          id: 10 + i,
          code: 'custom_$i',
          label: 'S$i',
          category: SymptomCategory.other,
          isCustom: true,
        ),
    ];
    final text = partnerMessage(
      l10n,
      shareOf({PartnerField.symptoms}, symptoms: many),
      iso,
    );
    expect(text, contains('S7'));
    expect(text, isNot(contains('S8')));
  });
}
