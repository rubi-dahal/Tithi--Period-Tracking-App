import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_colors.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/calendar/domain/calendar_month.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';

/// Month view with colour-coded days. Colour is never the only signal:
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
                child: Text(
                  context.monthYear(_month),
                  key: const Key('monthTitle'),
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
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
                  Expanded(child: _DayCell(day: days[week * 7 + d])),
              ],
            ),
          const SizedBox(height: 16),
          const _Legend(),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day});

  final CalendarDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final phases = Theme.of(context).extension<PhaseColors>()!;
    final text = Theme.of(context).textTheme;
    final details = [
      if (day.isToday) l10n.semToday,
      if (day.isPeriod) l10n.semPeriod,
      if (day.isPredictedPeriod) l10n.semPredicted,
      if (day.isFertile) l10n.semFertile,
      if (day.hasLog) l10n.semLogged,
    ];
    final label = [context.longDate(day.date), ...details].join(', ');

    final Color? fill;
    final Color textColor;
    if (day.isPeriod) {
      fill = phases.menstrual;
      textColor = scheme.brightness == Brightness.dark
          ? scheme.surface
          : Colors.white;
    } else if (day.isFertile) {
      fill = phases.ovulatory.withValues(alpha: 0.18);
      textColor = scheme.onSurface;
    } else {
      fill = null;
      textColor = day.inMonth ? scheme.onSurface : scheme.onSurfaceVariant;
    }

    return Semantics(
      container: true,
      button: !day.isFuture,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: Key('day_${day.date.toIso()}'),
        borderRadius: BorderRadius.circular(24),
        onTap: day.isFuture
            ? null
            : () => context.push('/log/${day.date.toIso()}'),
        child: AspectRatio(
          aspectRatio: 1,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: CustomPaint(
              painter: _CellPainter(
                fill: fill,
                predictedColor: day.isPredictedPeriod ? phases.menstrual : null,
                todayRing: day.isToday ? scheme.primary : null,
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
                  if (day.hasLog || day.isFertile)
                    Positioned(
                      bottom: 4,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: day.isPeriod
                              ? textColor
                              : (day.hasLog
                                    ? scheme.primary
                                    : phases.ovulatory),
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
  _CellPainter({this.fill, this.predictedColor, this.todayRing});

  final Color? fill;
  final Color? predictedColor;
  final Color? todayRing;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    if (fill != null) canvas.drawCircle(c, r, Paint()..color = fill!);
    if (predictedColor != null) {
      // Dashed circle for a predicted period day.
      final paint = Paint()
        ..color = predictedColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      const dashes = 12;
      final rect = Rect.fromCircle(center: c, radius: r - 1);
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(
          rect,
          i * 2 * 3.14159 / dashes,
          3.14159 / dashes,
          false,
          paint,
        );
      }
    }
    if (todayRing != null) {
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
      old.predictedColor != predictedColor ||
      old.todayRing != todayRing;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final phases = Theme.of(context).extension<PhaseColors>()!;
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
              CustomPaint(painter: _CellPainter(fill: phases.menstrual)),
              l10n.legendPeriod,
            ),
            item(
              CustomPaint(
                painter: _CellPainter(predictedColor: phases.menstrual),
              ),
              l10n.legendPredicted,
            ),
            item(
              CustomPaint(
                painter: _CellPainter(
                  fill: phases.ovulatory.withValues(alpha: 0.18),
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
