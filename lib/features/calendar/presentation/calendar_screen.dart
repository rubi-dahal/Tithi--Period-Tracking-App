import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/calendar/domain/calendar_month.dart';
import 'package:tithi/features/calendar/presentation/period_editor_page.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/period_editor.dart';

/// Month view with colour-coded days, an "Add period" button, and a menu on
/// each past day to log it or set a period's start or end, for any month or
/// year. Colour is never the only signal:
/// period days are filled, predicted days dashed, fertile days tinted with a
/// dot, today ringed, and every day has a full spoken description.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late LocalDate _month = CalendarMonth.firstOfMonth(ref.read(todayProvider));

  void _shift(int months) =>
      setState(() => _month = LocalDate(_month.year, _month.month + months, 1));

  /// Jump to any month, back as far as the period editor allows.
  Future<void> _chooseMonth() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: (_month.isAfter(today) ? today : _month).toDateTimeUtc(),
      firstDate: DateTime.utc(today.year - PeriodEditor.maxYearsBack),
      lastDate: today.addDays(366).toDateTimeUtc(),
      initialDatePickerMode: DatePickerMode.year,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(
        () =>
            _month = CalendarMonth.firstOfMonth(LocalDate.fromDateTime(picked)),
      );
    }
  }

  Future<void> _edit({
    Cycle? editing,
    LocalDate? start,
    LocalDate? end,
    bool ongoing = false,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final result = await openPeriodEditor(
      context,
      editing: editing,
      start: start,
      end: end,
      ongoing: ongoing,
    );
    if (result == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result == PeriodEditResult.saved
              ? l10n.periodSaved
              : l10n.periodDeleted,
        ),
      ),
    );
  }

  /// Tapping a past day or today: log it, or use it as a period's start or
  /// end, or edit the period it belongs to.
  Future<void> _onDayTap(LocalDate day) async {
    final l10n = context.l10n;
    // A "Period saved" note would sit over the menu's last item.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final today = ref.read(todayProvider);
    final cycles = ref.read(cyclesProvider).value ?? const <Cycle>[];
    final inPeriod = PeriodEditor.periodOn(day, existing: cycles, today: today);
    final ending = inPeriod == null
        ? PeriodEditor.periodEndingOn(day, existing: cycles)
        : null;
    final action = await showModalBottomSheet<_DayAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  context.fullDate(day),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                key: const Key('dayActionLog'),
                leading: const Icon(Icons.edit_note),
                title: Text(l10n.dayActionLog),
                onTap: () => Navigator.of(context).pop(_DayAction.log),
              ),
              if (inPeriod != null)
                ListTile(
                  key: const Key('dayActionEditPeriod'),
                  leading: const Icon(Icons.edit_calendar_outlined),
                  title: Text(l10n.dayActionEditPeriod),
                  onTap: () => Navigator.of(context).pop(_DayAction.edit),
                )
              else ...[
                ListTile(
                  key: const Key('dayActionStart'),
                  leading: const Icon(Icons.first_page),
                  title: Text(l10n.dayActionStart),
                  onTap: () => Navigator.of(context).pop(_DayAction.start),
                ),
                if (ending != null)
                  ListTile(
                    key: const Key('dayActionEnd'),
                    leading: const Icon(Icons.last_page),
                    title: Text(l10n.dayActionEnd),
                    onTap: () => Navigator.of(context).pop(_DayAction.end),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _DayAction.log:
        await context.push('/log/${day.toIso()}');
      case _DayAction.edit:
        await _edit(editing: inPeriod);
      case _DayAction.start:
        final typical =
            ref.read(settingsProvider).value?.averagePeriodLength ?? 5;
        final guess = day.addDays(typical - 1);
        final later = cycles.any((c) => c.startDate.isAfter(day));
        // Still going if it would reach past today and nothing came after.
        final ongoing = !later && !guess.isBefore(today);
        await _edit(start: day, end: ongoing ? null : guess, ongoing: ongoing);
      case _DayAction.end:
        await _edit(editing: ending, end: day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final start = CalendarMonth.gridStart(_month);
    final logs =
        ref.watch(dayLogsInRangeProvider((start, start.addDays(41)))).value ??
        const [];
    final cycles = ref.watch(cyclesProvider).value ?? const [];
    final snapshot = ref.watch(cycleSnapshotProvider).value;
    final days = CalendarMonth.build(
      month: _month,
      today: today,
      cycles: cycles,
      logs: logs,
      periodLength: snapshot?.estimatedPeriodLength ?? 5,
      snapshot: snapshot,
    );
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.navCalendar)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('prevMonth'),
                tooltip: l10n.calendarPrevMonth,
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: TextButton(
                  key: const Key('chooseMonth'),
                  onPressed: _chooseMonth,
                  child: Text(
                    context.monthYear(_month),
                    key: const Key('monthTitle'),
                    textAlign: TextAlign.center,
                    style: text.titleLarge,
                    semanticsLabel:
                        '${context.monthYear(_month)}, '
                        '${l10n.calendarChooseMonth}',
                  ),
                ),
              ),
              IconButton(
                key: const Key('nextMonth'),
                tooltip: l10n.calendarNextMonth,
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton.tonalIcon(
                key: const Key('addPeriod'),
                onPressed: _edit,
                icon: const Icon(Icons.add),
                label: Text(l10n.calendarAddPeriod),
              ),
              if (_month != CalendarMonth.firstOfMonth(today))
                OutlinedButton.icon(
                  key: const Key('thisMonth'),
                  onPressed: () => setState(
                    () => _month = CalendarMonth.firstOfMonth(today),
                  ),
                  icon: const Icon(Icons.today),
                  label: Text(l10n.calendarThisMonth),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final w in context.weekdayInitials)
                  Expanded(
                    child: Text(
                      w,
                      textAlign: TextAlign.center,
                      style: text.labelMedium,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (var week = 0; week < 6; week++)
            Row(
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: _DayCell(day: days[week * 7 + d], onTap: _onDayTap),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          const _Legend(),
        ],
      ),
    );
  }
}

enum _DayAction { log, edit, start, end }

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.onTap});

  final CalendarDay day;
  final ValueChanged<LocalDate> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final phases = Theme.of(context).extension<PhaseStyle>()!;
    final text = Theme.of(context).textTheme;
    final details = [
      if (day.isToday) l10n.semToday,
      if (day.isPeriod) l10n.semPeriod,
      if (day.isPredictedPeriod) l10n.semPredicted,
      if (day.isFertile) l10n.semFertile,
      if (day.hasLog) l10n.semLogged,
    ];
    final label = [context.longDate(day.date), ...details].join(', ');

    // Never colour alone: a period day is a filled disc, a predicted one a
    // dashed ring, a fertile one a dotted ring on a faint fill, today a
    // solid ring, and a logged day has a dot. Tones only add to that.
    final textColor = day.isPeriod
        ? phases.onPeriod
        : (day.inMonth ? scheme.onSurface : scheme.onSurfaceVariant);

    return Semantics(
      container: true,
      button: !day.isFuture,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: Key('day_${day.date.toIso()}'),
        borderRadius: BorderRadius.circular(24),
        onTap: day.isFuture ? null : () => onTap(day.date),
        child: AspectRatio(
          aspectRatio: 1,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: CustomPaint(
              painter: _CellPainter(
                fill: day.isPeriod
                    ? phases.period
                    : (day.isFertile ? phases.fertileFill : null),
                dashed: day.isPredictedPeriod && !day.isPeriod
                    ? phases.marker
                    : null,
                dotted: day.isFertile && !day.isPeriod ? phases.marker : null,
                todayRing: day.isToday ? scheme.primary : null,
                todayGap: day.isToday && day.isPeriod ? scheme.surface : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: day.inMonth ? 1 : 0.55,
                    child: Text(
                      '${day.date.day}',
                      style: text.bodyMedium?.copyWith(color: textColor),
                    ),
                  ),
                  if (day.hasLog)
                    Positioned(
                      bottom: 4,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: day.isPeriod ? textColor : scheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CellPainter extends CustomPainter {
  _CellPainter({
    this.fill,
    this.dashed,
    this.dotted,
    this.todayRing,
    this.todayGap,
  });

  /// A filled disc (a period day) or a faint fill (a fertile day).
  final Color? fill;

  /// A dashed ring: a predicted period day.
  final Color? dashed;

  /// A ring of dots: a fertile day.
  final Color? dotted;

  /// A solid ring: today.
  final Color? todayRing;

  /// A thin gap between a filled disc and today's ring, so the ring shows.
  final Color? todayGap;

  static const double _twoPi = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    if (fill != null) canvas.drawCircle(c, r, Paint()..color = fill!);
    if (dashed != null) {
      final paint = Paint()
        ..color = dashed!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      const dashes = 8;
      final rect = Rect.fromCircle(center: c, radius: r - 1);
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(
          rect,
          i * _twoPi / dashes,
          _twoPi / dashes * 0.55,
          false,
          paint,
        );
      }
    }
    if (dotted != null) {
      final paint = Paint()..color = dotted!;
      const dots = 16;
      final dotR = math.max(1.1, r * 0.06);
      for (var i = 0; i < dots; i++) {
        final a = i * _twoPi / dots;
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * (r - dotR),
          dotR,
          paint,
        );
      }
    }
    if (todayRing != null) {
      if (todayGap != null) {
        canvas.drawCircle(
          c,
          r - 2.6,
          Paint()
            ..color = todayGap!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = todayRing!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }

  @override
  bool shouldRepaint(_CellPainter old) =>
      old.fill != fill ||
      old.dashed != dashed ||
      old.dotted != dotted ||
      old.todayRing != todayRing ||
      old.todayGap != todayGap;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final phases = Theme.of(context).extension<PhaseStyle>()!;
    Widget item(Widget swatch, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox.square(dimension: 22, child: swatch),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            item(
              CustomPaint(painter: _CellPainter(fill: phases.period)),
              l10n.legendPeriod,
            ),
            item(
              CustomPaint(painter: _CellPainter(dashed: phases.marker)),
              l10n.legendPredicted,
            ),
            item(
              CustomPaint(
                painter: _CellPainter(
                  fill: phases.fertileFill,
                  dotted: phases.marker,
                ),
              ),
              l10n.legendFertile,
            ),
            item(
              CustomPaint(painter: _CellPainter(todayRing: scheme.primary)),
              l10n.legendToday,
            ),
            item(
              Center(
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary,
                  ),
                ),
              ),
              l10n.legendLogged,
            ),
          ],
        ),
      ),
    );
  }
}
