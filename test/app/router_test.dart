import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/time/local_date.dart';

void main() {
  group('redirectFor', () {
    test('while settings load, everything waits on the loading screen', () {
      expect(
        redirectFor(location: Routes.today, onboardingDone: null),
        Routes.loading,
      );
      expect(
        redirectFor(location: Routes.loading, onboardingDone: null),
        isNull,
      );
    });

    test('before onboarding, every route leads to onboarding', () {
      for (final loc in [
        Routes.loading,
        Routes.today,
        Routes.calendar,
        Routes.settings,
        '/log/2026-12-15',
      ]) {
        expect(
          redirectFor(location: loc, onboardingDone: false),
          Routes.onboarding,
          reason: loc,
        );
      }
      expect(
        redirectFor(location: Routes.onboarding, onboardingDone: false),
        isNull,
      );
    });

    test('after onboarding, loading and onboarding go to Today', () {
      expect(
        redirectFor(location: Routes.onboarding, onboardingDone: true),
        Routes.today,
      );
      expect(
        redirectFor(location: Routes.loading, onboardingDone: true),
        Routes.today,
      );
    });

    test('after onboarding, normal routes are left alone', () {
      for (final loc in [
        Routes.today,
        Routes.calendar,
        Routes.settings,
        '/log/2026-12-15',
        '/log/2026-12-15/pain',
      ]) {
        expect(
          redirectFor(location: loc, onboardingDone: true),
          isNull,
          reason: loc,
        );
      }
    });
  });

  test('log route uses the ISO date', () {
    expect(Routes.log(LocalDate(2026, 3, 7)), '/log/2026-03-07');
  });

  group('loggableDate', () {
    final today = LocalDate(2026, 12, 15);

    test('accepts today and past days', () {
      expect(loggableDate('2026-12-15', today), today);
      expect(loggableDate('2020-02-29', today), LocalDate(2020, 2, 29));
    });

    test('refuses future days, bad dates and nothing', () {
      expect(loggableDate('2026-12-16', today), isNull);
      expect(loggableDate('2026-13-01', today), isNull);
      expect(loggableDate('yesterday', today), isNull);
      expect(loggableDate(null, today), isNull);
    });
  });
}
