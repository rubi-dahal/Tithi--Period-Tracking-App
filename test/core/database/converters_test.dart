import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/converters.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  test('LocalDateConverter stores epoch days', () {
    const c = LocalDateConverter();
    final d = LocalDate(2026, 12, 15);
    expect(c.toSql(d), d.epochDay);
    expect(c.fromSql(d.epochDay), d);
  });

  group('ConditionModesConverter', () {
    const c = ConditionModesConverter();

    test('round-trips and sorts names', () {
      final modes = {ConditionMode.pcos, ConditionMode.endometriosis};
      expect(c.toSql(modes), 'endometriosis,pcos');
      expect(c.fromSql(c.toSql(modes)), modes);
    });

    test('empty string is an empty set', () {
      expect(c.fromSql(''), isEmpty);
      expect(c.toSql({}), '');
    });

    test('ignores names from a newer app version', () {
      expect(c.fromSql('pcos,somethingNew'), {ConditionMode.pcos});
    });
  });
}
