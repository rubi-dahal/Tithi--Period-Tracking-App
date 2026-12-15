import 'package:drift/drift.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Stores a [LocalDate] as its epoch-day integer.
class LocalDateConverter extends TypeConverter<LocalDate, int> {
  const LocalDateConverter();

  @override
  LocalDate fromSql(int fromDb) => LocalDate.fromEpochDay(fromDb);

  @override
  int toSql(LocalDate value) => value.epochDay;
}

/// Stores a set of condition modes as a comma-separated list of names,
/// e.g. `pcos,endometriosis`. Unknown names (from a newer app version)
/// are ignored rather than crashing.
class ConditionModesConverter
    extends TypeConverter<Set<ConditionMode>, String> {
  const ConditionModesConverter();

  @override
  Set<ConditionMode> fromSql(String fromDb) {
    if (fromDb.isEmpty) return {};
    final byName = {for (final m in ConditionMode.values) m.name: m};
    return {
      for (final name in fromDb.split(','))
        if (byName[name] != null) byName[name]!,
    };
  }

  @override
  String toSql(Set<ConditionMode> value) {
    final names = value.map((m) => m.name).toList()..sort();
    return names.join(',');
  }
}
