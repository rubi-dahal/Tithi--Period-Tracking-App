import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/home_widget/domain/widget_payload.dart';
import 'package:tithi/features/home_widget/widget_providers.dart';
import 'package:tithi/features/home_widget/widget_sync.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/fake_platform.dart';

void main() {
  final today = LocalDate(2026, 12, 15);
  final copy = L10nWidgetCopy(lookupAppLocalizations(const Locale('en')));

  CycleSnapshot snapshot({
    int lastStartAgo = 10,
    LifeStage stage = LifeStage.track,
  }) {
    final last = today.addDays(-lastStartAgo);
    return const CycleEngine().analyze(
      EngineInput(
        today: today,
        lifeStage: stage,
        cycles: [
          for (var i = 3; i >= 0; i--)
            Cycle(
              startDate: last.addDays(-28 * i),
              periodEndDate: last.addDays(-28 * i + 4),
            ),
        ],
      ),
    );
  }

  WidgetPayload build(
    CycleSnapshot? s, {
    bool discreet = false,
    ThemeChoice palette = ThemeChoice.dustyRose,
  }) => WidgetPayload.build(
    snapshot: s,
    discreet: discreet,
    today: today,
    copy: copy,
    palette: palette,
  );

  group('WidgetPayload', () {
    test('today: cycle day, phase and days until the period', () {
      final s = snapshot();
      final p = build(s);
      expect(p.days, hasLength(WidgetPayload.daysAhead));
      final days = today.daysUntil(s.nextPeriod!.expected);
      expect(
        p.days[today.epochDay],
        WidgetDay(
          'Cycle day 11',
          'Follicular phase · period in about $days days',
        ),
      );
    });

    test('during a logged period: the period day', () {
      final p = build(snapshot(lastStartAgo: 1));
      expect(
        p.days[today.epochDay],
        const WidgetDay('Cycle day 2', 'Period · day 2'),
      );
    });

    test('a predicted period reads "expected", never as fact', () {
      final s = snapshot();
      final p = build(s);
      final expected = s.nextPeriod!.expected;
      expect(
        p.days[expected.epochDay],
        const WidgetDay('Cycle day 1', 'Period expected'),
      );
      final dayBefore = p.days[expected.addDays(-1).epochDay]!;
      expect(dayBefore.body, 'Luteal phase · period may start tomorrow');
    });

    test('discreet: only the day number; no period, phase or cycle words', () {
      final p = build(snapshot(), discreet: true);
      expect(p.days[today.epochDay], const WidgetDay('Day 11', 'Tithi'));
      final json = p.toJson().toLowerCase();
      for (final word in [
        'period',
        'cycle',
        'follicular',
        'luteal',
        'ovulat',
        'menstrual',
        'fertile',
      ]) {
        expect(json, isNot(contains(word)), reason: word);
      }
    });

    test('nothing to forecast: only the neutral fallback', () {
      for (final s in [
        null,
        snapshot(stage: LifeStage.pregnancy),
        snapshot(stage: LifeStage.menopause),
        snapshot(lastStartAgo: 45),
      ]) {
        final p = build(s);
        expect(p.days, isEmpty);
        expect(p.fallback, const WidgetDay('Tithi', 'Open Tithi to log today'));
      }
    });

    test('JSON shape the native widget reads', () {
      final p = build(snapshot());
      final map = jsonDecode(p.toJson()) as Map<String, dynamic>;
      expect(map['v'], 1);
      expect(map['fallback'], ['Tithi', 'Open Tithi to log today']);
      final days = map['days'] as Map<String, dynamic>;
      expect(days['${today.epochDay}'], [
        p.days[today.epochDay]!.title,
        p.days[today.epochDay]!.body,
      ]);
    });

    test('the JSON names the palette so the widget can match the app', () {
      for (final choice in ThemeChoice.values) {
        final map = jsonDecode(
          build(snapshot(), palette: choice).toJson(),
        ) as Map<String, dynamic>;
        expect(map['palette'], choice.name);
      }
      // The native side picks a layout by these exact names.
      final kotlin = File(
        'android/app/src/main/kotlin/com/tithi/periodtracker/'
        'TithiWidgetProvider.kt',
      ).readAsStringSync();
      for (final choice in ThemeChoice.values) {
        expect(kotlin, contains('"${choice.name}"'));
      }
      expect(
        build(snapshot(), palette: ThemeChoice.plum),
        isNot(build(snapshot())),
      );
    });

    test('equal payloads compare equal', () {
      expect(build(snapshot()), build(snapshot()));
      expect(build(snapshot()), isNot(build(snapshot(), discreet: true)));
    });
  });

  group('WidgetSync', () {
    test('no widget placed: stores nothing (and clears once)', () async {
      final gateway = FakeHomeWidgetGateway();
      final sync = WidgetSync(gateway);
      await sync.apply(build(snapshot()), today: today);
      await sync.apply(build(snapshot(), discreet: true), today: today);
      expect(gateway.published, isEmpty);
      expect(gateway.stored, isNull);
      expect(gateway.clears, 1);
    });

    test('a placed widget gets the payload and midnight redraws', () async {
      final gateway = FakeHomeWidgetGateway(placed: true);
      final sync = WidgetSync(gateway);
      final p = build(snapshot());
      await sync.apply(p, today: today);
      expect(gateway.stored, p.toJson());
      expect(gateway.scheduled, hasLength(WidgetPayload.daysAhead));
      expect(gateway.scheduled.first, DateTime(2026, 12, 16, 0, 1));
    });

    test('unchanged payload is not republished unless rechecked', () async {
      final gateway = FakeHomeWidgetGateway(placed: true);
      final sync = WidgetSync(gateway);
      await sync.apply(build(snapshot()), today: today);
      await sync.apply(build(snapshot()), today: today);
      expect(gateway.published, hasLength(1));
      await sync.apply(build(snapshot()), today: today, recheck: true);
      expect(gateway.published, hasLength(2));
    });

    test('turning discreet mode on replaces the stored words', () async {
      final gateway = FakeHomeWidgetGateway(placed: true);
      final sync = WidgetSync(gateway);
      await sync.apply(build(snapshot()), today: today);
      await sync.apply(build(snapshot(), discreet: true), today: today);
      expect(gateway.stored, isNot(contains('Cycle')));
      expect(gateway.stored, contains('Day 11'));
    });

    test('the widget removed: data is cleared', () async {
      final gateway = FakeHomeWidgetGateway(placed: true);
      final sync = WidgetSync(gateway);
      await sync.apply(build(snapshot()), today: today);
      gateway.placed = false;
      await sync.apply(build(snapshot()), today: today, recheck: true);
      expect(gateway.stored, isNull);
    });
  });
}
