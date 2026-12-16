import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';

/// One notification to schedule. [at] is a wall-clock time in the device's
/// time zone; the scheduler turns it into an absolute moment.
@immutable
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.type,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final ReminderType type;
  final DateTime at;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.id == id &&
      other.type == type &&
      other.at == at &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(id, type, at, title, body);

  @override
  String toString() => 'PlannedNotification($id, ${type.name}, $at, $title)';
}

/// The words of each notification. Implemented with the app's
/// localizations; tests can use them directly.
abstract interface class ReminderCopy {
  /// Discreet mode: the same neutral words for every reminder.
  String get discreetTitle;
  String get discreetBody;

  String get periodTitle;
  String periodBody(int daysAhead);
  String get fertileTitle;
  String fertileBody(int daysAhead);
  String medicationTitle(String name);
  String get medicationBody;
  String get productTitle;
  String productBody(int hours);

  /// "Is your period here?". Never includes the user's name.
  String get lateTitle;
  String get lateBody;
}

@immutable
class ReminderPlanInput {
  const ReminderPlanInput({
    required this.now,
    required this.settings,
    required this.discreet,
    this.snapshot,
    this.medications = const [],
    this.dosesToday = const [],
    this.lastProductChange,
    this.lateAskFrom,
  });

  /// Local wall-clock time.
  final DateTime now;
  final List<ReminderSetting> settings;
  final bool discreet;
  final CycleSnapshot? snapshot;
  final List<Medication> medications;

  /// Doses already marked today; those are not reminded again.
  final List<MedicationLog> dosesToday;
  final DateTime? lastProductChange;

  /// The first day "Is your period here?" may be asked
  /// ([LatePeriod.firstAskDay]); null when it does not apply.
  final LocalDate? lateAskFrom;
}

/// Works out every reminder for the next [horizonDays] days. Pure: the
/// same input always gives the same list, sorted by time.
///
/// The whole list is rescheduled whenever anything it depends on changes,
/// and whenever the app comes back to the foreground, so it never needs
/// to look further ahead than a few weeks.
abstract final class ReminderPlanner {
  static const int horizonDays = 30;

  /// Android allows about 500 pending alarms per app; this stays well
  /// below that.
  static const int maxScheduled = 400;

  static const int periodId = 1;
  static const int fertileId = 2;
  static const int productId = 3;
  static const int lateId = 4;
  static const int firstMedicationId = 100;

  static List<PlannedNotification> plan(
    ReminderPlanInput input,
    ReminderCopy copy,
  ) {
    final now = input.now;
    final today = LocalDate.fromDateTime(now);
    final settings = {for (final s in input.settings) s.type: s};
    final out = <PlannedNotification>[];

    PlannedNotification make(
      int id,
      ReminderType type,
      DateTime at,
      String title,
      String body,
    ) => PlannedNotification(
      id: id,
      type: type,
      at: at,
      title: input.discreet ? copy.discreetTitle : title,
      body: input.discreet ? copy.discreetBody : body,
    );

    bool inWindow(DateTime at) =>
        at.isAfter(now) &&
        !LocalDate.fromDateTime(at).isAfter(today.addDays(horizonDays));

    final snapshot = input.snapshot;
    final predicting = snapshot?.status == EngineStatus.active;

    // Period: a few days before the predicted range starts.
    final period = settings[ReminderType.period];
    final next = snapshot?.nextPeriod;
    if (period != null && period.enabled && predicting && next != null) {
      final at = _at(next.range.start.addDays(-period.leadDays), period.time);
      if (inWindow(at)) {
        out.add(
          make(
            periodId,
            ReminderType.period,
            at,
            copy.periodTitle,
            copy.periodBody(period.leadDays),
          ),
        );
      }
    }

    // Fertile window: before it begins. If this cycle's window has already
    // begun, the next cycle's (one predicted cycle length later).
    final fertile = settings[ReminderType.fertileWindow];
    final window = snapshot?.fertileWindow?.window;
    if (fertile != null &&
        fertile.enabled &&
        predicting &&
        window != null &&
        next != null) {
      var at = _at(window.start.addDays(-fertile.leadDays), fertile.time);
      if (!at.isAfter(now)) {
        at = _at(
          window.start.addDays(next.predictedCycleLength - fertile.leadDays),
          fertile.time,
        );
      }
      if (inWindow(at)) {
        out.add(
          make(
            fertileId,
            ReminderType.fertileWindow,
            at,
            copy.fertileTitle,
            copy.fertileBody(fertile.leadDays),
          ),
        );
      }
    }

    // Product change: some hours after the last product was added today.
    final product = settings[ReminderType.productChange];
    final changed = input.lastProductChange;
    if (product != null && product.enabled && changed != null) {
      final at = changed.add(Duration(hours: product.intervalHours));
      if (inWindow(at)) {
        out.add(
          make(
            productId,
            ReminderType.productChange,
            at,
            copy.productTitle,
            copy.productBody(product.intervalHours),
          ),
        );
      }
    }

    // Is your period here: one notification at a time, on the first day it
    // applies (or the next one, once today's time has passed). The plan is
    // rebuilt on every change and when the app opens, so it can never come
    // more than once a day, and stops as soon as a period is logged.
    final late = settings[ReminderType.latePeriod];
    final askFrom = input.lateAskFrom;
    if (late != null && late.enabled && askFrom != null) {
      final day = askFrom.isAfter(today) ? askFrom : today;
      var at = _at(day, late.time);
      if (!at.isAfter(now)) at = _at(day.addDays(1), late.time);
      if (inWindow(at)) {
        out.add(
          make(
            lateId,
            ReminderType.latePeriod,
            at,
            copy.lateTitle,
            copy.lateBody,
          ),
        );
      }
    }

    // Medications: each due dose at its time, except ones already marked.
    final meds = settings[ReminderType.medication];
    if (meds != null && meds.enabled) {
      final medications = [
        for (final m in input.medications)
          if (m.active && m.id != null && m.schedule.reminderTime != null) m,
      ]..sort((a, b) => a.id!.compareTo(b.id!));
      final marked = {for (final d in input.dosesToday) d.medicationId};
      final doses = <(DateTime, Medication)>[];
      for (final m in medications) {
        final time = m.schedule.reminderTime!;
        for (var d = 0; d <= horizonDays; d++) {
          final date = today.addDays(d);
          if (!m.isDueOn(date)) continue;
          if (d == 0 && marked.contains(m.id)) continue;
          final at = _at(date, time);
          if (inWindow(at)) doses.add((at, m));
        }
      }
      doses.sort((a, b) => a.$1.compareTo(b.$1));
      for (final (i, (at, m)) in doses.indexed) {
        out.add(
          make(
            firstMedicationId + i,
            ReminderType.medication,
            at,
            copy.medicationTitle(m.name),
            copy.medicationBody,
          ),
        );
      }
    }

    out.sort((a, b) {
      final byTime = a.at.compareTo(b.at);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return out.length <= maxScheduled ? out : out.sublist(0, maxScheduled);
  }

  static DateTime _at(LocalDate date, TimeOfDayValue time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
