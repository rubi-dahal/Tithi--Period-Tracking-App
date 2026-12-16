import 'package:meta/meta.dart';
import 'package:tithi/core/model_utils.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

/// The reminders Tithi can send. Each has one settings row.
///
/// [latePeriod] (schema v9) asks "Is your period here?" once a day when a
/// period seems late. Like every reminder it starts switched off.
enum ReminderType {
  period,
  fertileWindow,
  medication,
  productChange,
  latePeriod,
}

/// How one kind of reminder is set up. All reminders are off until the user
/// turns them on (and grants the notification permission).
@immutable
class ReminderSetting {
  const ReminderSetting({
    required this.type,
    this.enabled = false,
    this.time = defaultTime,
    this.leadDays = 0,
    this.intervalHours = defaultIntervalHours,
  });

  /// The defaults for each type, used to seed the database.
  factory ReminderSetting.defaults(ReminderType type) => switch (type) {
    ReminderType.period => const ReminderSetting(
      type: ReminderType.period,
      leadDays: 2,
    ),
    ReminderType.fertileWindow => const ReminderSetting(
      type: ReminderType.fertileWindow,
      leadDays: 1,
    ),
    ReminderType.medication => const ReminderSetting(
      type: ReminderType.medication,
    ),
    ReminderType.productChange => const ReminderSetting(
      type: ReminderType.productChange,
    ),
    ReminderType.latePeriod => const ReminderSetting(
      type: ReminderType.latePeriod,
      time: TimeOfDayValue(19, 0),
    ),
  };

  static const defaultTime = TimeOfDayValue(9, 0);
  static const int maxLeadDays = 7;

  /// Hours after a product is logged before the "time to change" reminder.
  /// Tampons should not be worn for more than 8 hours.
  static const int defaultIntervalHours = 6;
  static const int minIntervalHours = 2;
  static const int maxIntervalHours = 8;

  final ReminderType type;
  final bool enabled;

  /// Time of day for period and fertile-window reminders. Medications use
  /// their own time; product changes are counted from when one was logged.
  final TimeOfDayValue time;

  /// Days before the predicted start (period, fertile window).
  final int leadDays;

  /// Hours until a product change reminder.
  final int intervalHours;

  void validate() {
    checkRange(leadDays, 0, maxLeadDays, 'leadDays');
    checkRange(intervalHours, minIntervalHours, maxIntervalHours, 'interval');
  }

  ReminderSetting copyWith({
    bool? enabled,
    TimeOfDayValue? time,
    int? leadDays,
    int? intervalHours,
  }) => ReminderSetting(
    type: type,
    enabled: enabled ?? this.enabled,
    time: time ?? this.time,
    leadDays: leadDays ?? this.leadDays,
    intervalHours: intervalHours ?? this.intervalHours,
  );

  @override
  bool operator ==(Object other) =>
      other is ReminderSetting &&
      other.type == type &&
      other.enabled == enabled &&
      other.time == time &&
      other.leadDays == leadDays &&
      other.intervalHours == intervalHours;

  @override
  int get hashCode => Object.hash(type, enabled, time, leadDays, intervalHours);

  @override
  String toString() =>
      'ReminderSetting(${type.name}, enabled: $enabled, $time, '
      'lead: $leadDays, every: ${intervalHours}h)';
}

abstract interface class ReminderRepository {
  /// One setting per [ReminderType], in enum order.
  Stream<List<ReminderSetting>> watchAll();
  Future<List<ReminderSetting>> getAll();
  Future<void> save(ReminderSetting setting);
}
