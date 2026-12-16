import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/moon_phase.dart';
import 'package:tithi/core/widgets/tithi_mark.dart';
import 'package:tithi/features/conditions/domain/mode_advisor.dart';
import 'package:tithi/features/conditions/domain/stage_progress.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/home/domain/greeting.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/insights/insights_providers.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Today: greeting, moon, cycle day and phase, next-period range with
/// confidence and
/// "why", fertile-window estimate, phase tips, and a one-tap "Log today".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final snapshot = ref.watch(cycleSnapshotProvider);
    final today = ref.watch(todayProvider);
    final todayLog = ref.watch(dayLogProvider(today)).value;
    return Scaffold(
      body: SafeArea(
        child: switch (snapshot) {
          AsyncData(:final value) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              _GreetingHeader(today: today),
              const SizedBox(height: 16),
              _MoonHeader(snapshot: value),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('logToday'),
                onPressed: () => context.push('/log/${today.toIso()}'),
                icon: Icon(todayLog == null ? Icons.add : Icons.edit_outlined),
                label: Text(
                  todayLog == null ? l10n.homeLogToday : l10n.homeEditToday,
                ),
              ),
              const SizedBox(height: 16),
              ..._statusCards(context, value),
              ?_stageCard(ref),
              for (final n in ref.watch(modeNoticesProvider))
                _NoticeCard(notice: n),
              ?_pmsCard(ref),
              if (value.phase != null) _TipsCard(phase: value.phase!),
            ],
          ),
          AsyncError() => Center(child: Text(l10n.homeNoDataBody)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  List<Widget> _statusCards(BuildContext context, CycleSnapshot s) {
    final l10n = context.l10n;
    return switch (s.status) {
      EngineStatus.noData => [
        _InfoCard(title: l10n.homeNoDataTitle, body: l10n.homeNoDataBody),
      ],
      EngineStatus.paused => [
        _InfoCard(title: l10n.homePausedTitle, body: l10n.homePausedBody),
      ],
      EngineStatus.notPredicting => [
        _InfoCard(title: l10n.homeMenopauseTitle, body: l10n.homeMenopauseBody),
      ],
      EngineStatus.late => [
        _InfoCard(
          key: const Key('lateCard'),
          title: l10n.homeLateTitle(s.daysLate!),
          body: l10n.homeLateBody,
          icon: Icons.schedule,
        ),
        _NextPeriodCard(snapshot: s),
      ],
      EngineStatus.active => [
        _NextPeriodCard(snapshot: s),
        if (s.fertileWindow != null) _FertileCard(window: s.fertileWindow!),
      ],
    };
  }
}

/// "Good evening, Asha" and today's date. The part of the day follows the
/// device's clock; with no name, the greeting has none.
class _GreetingHeader extends ConsumerWidget {
  const _GreetingHeader({required this.today});

  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final part = ref.watch(dayPartProvider);
    final name = ref.watch(settingsProvider.select((s) => s.value?.userName));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            key: const Key('greeting'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.greeting(part, name),
                  style: text.headlineMedium,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.longDate(today),
                style: text.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const TithiMark(key: Key('homeMark'), size: 44),
      ],
    );
  }
}

class _MoonHeader extends StatelessWidget {
  const _MoonHeader({required this.snapshot});

  final CycleSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final day = snapshot.cycleDay;
    final phase = snapshot.phase;
    final phaseName = phase == null ? null : l10n.phase(phase);
    return Column(
      children: [
        MoonPhase(
          key: const Key('moon'),
          fraction: snapshot.moonFraction ?? 0,
          size: 168,
          semanticLabel: day != null && phaseName != null
              ? l10n.moonSemantics(day, phaseName)
              : null,
        ),
        const SizedBox(height: 12),
        if (day != null)
          ExcludeSemantics(
            excluding: phaseName != null,
            child: Text(l10n.cycleDay(day), style: text.displaySmall),
          ),
        if (phaseName != null)
          ExcludeSemantics(
            child: Text(
              phaseName,
              style: text.titleMedium?.copyWith(
                color: _phaseColor(context, phase!),
              ),
            ),
          ),
      ],
    );
  }
}

Color _phaseColor(BuildContext context, CyclePhase phase) =>
    Theme.of(context).extension<PhaseStyle>()!.toneOf(phase);

class _NextPeriodCard extends StatelessWidget {
  const _NextPeriodCard({required this.snapshot});

  final CycleSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final p = snapshot.nextPeriod!;
    final days = snapshot.daysUntilExpected!;
    final why = p.source == PredictionSource.personalized
        ? [
            l10n.whyPersonal(p.basis.cyclesUsed),
            if (p.basis.usedOvulationSignal) l10n.whyPersonalSignal,
          ].join(' ')
        : p.basis.cyclesUsed == 0
        ? l10n.whyColdStart
        : l10n.whyBasedOnCycles(p.basis.cyclesUsed);
    return Card(
      key: const Key('nextPeriodCard'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeNextPeriodTitle, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              l10n.homeNextPeriodRange(
                context.shortDate(p.range.start),
                context.shortDate(p.range.end),
              ),
              style: text.headlineSmall,
            ),
            if (days >= 0) Text(l10n.homeNextPeriodInDays(days)),
            const SizedBox(height: 12),
            Chip(
              avatar: const Icon(Icons.insights_outlined, size: 18),
              label: Text(l10n.confidence(p.confidence)),
            ),
            const SizedBox(height: 8),
            Text(why, style: text.bodySmall),
            if (p.basis.irregular)
              Text(l10n.whyIrregular, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _FertileCard extends StatelessWidget {
  const _FertileCard({required this.window});

  final FertileWindow window;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const Key('fertileCard'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeFertileTitle, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              l10n.homeFertileRange(
                context.shortDate(window.window.start),
                context.shortDate(window.window.end),
              ),
              style: text.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(l10n.homeFertileDisclaimer, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard({required this.phase});

  final CyclePhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const Key('tipsCard'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeTipTitle, style: text.titleMedium),
            for (final (category, tip) in l10n.tips(phase)) ...[
              const SizedBox(height: 12),
              Text(category, style: text.labelLarge),
              Text(tip),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.body,
    this.icon = Icons.info_outline,
    super.key,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget? _stageCard(WidgetRef ref) {
  final settings = ref.watch(settingsProvider).value;
  final today = ref.watch(todayProvider);
  if (settings == null) return null;
  switch (settings.lifeStage) {
    case LifeStage.pregnancy:
      final progress = StageProgress.pregnancy(
        cycles: ref.watch(cyclesProvider).value ?? const [],
        today: today,
        stageStartedOn: settings.stageStartedOn,
      );
      return progress == null ? null : _PregnancyCard(progress: progress);
    case LifeStage.postpartum:
      final weeks = StageProgress.postpartumWeeks(
        today: today,
        stageStartedOn: settings.stageStartedOn,
      );
      return weeks == null ? null : _PostpartumCard(weeks: weeks);
    case LifeStage.track ||
        LifeStage.tryingToConceive ||
        LifeStage.perimenopause ||
        LifeStage.menopause:
      return null;
  }
}

Widget? _pmsCard(WidgetRef ref) {
  final report = ref.watch(pmsReportProvider);
  if (report == null ||
      (report.pattern != PmsPattern.pms &&
          report.pattern != PmsPattern.pmddLike)) {
    return null;
  }
  return _PmsCard(report: report);
}

class _PregnancyCard extends StatelessWidget {
  const _PregnancyCard({required this.progress});

  final PregnancyProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const Key('pregnancyCard'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pregnancyWeek(progress.week), style: text.titleLarge),
            const SizedBox(height: 4),
            Text(l10n.pregnancyDue(context.longDate(progress.dueDate))),
            const SizedBox(height: 8),
            Text(l10n.pregnancyHint, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _PostpartumCard extends StatelessWidget {
  const _PostpartumCard({required this.weeks});

  final int weeks;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const Key('postpartumCard'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.postpartumWeeks(weeks), style: text.titleLarge),
            const SizedBox(height: 8),
            Text(l10n.postpartumHint, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// A gentle note from the mode rules. Bleeding in pregnancy or after
/// menopause uses the stronger "Please check this" title.
class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});

  final ModeNotice notice;

  bool get _urgent =>
      notice.kind == NoticeKind.bleedingInPregnancy ||
      notice.kind == NoticeKind.bleedingAfterMenopause ||
      notice.kind == NoticeKind.manyProducts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: Key('notice_${notice.kind.name}'),
      color: _urgent ? scheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              _urgent ? Icons.priority_high : Icons.lightbulb_outline,
              color: _urgent ? scheme.onErrorContainer : scheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _urgent ? l10n.noticeUrgentTitle : l10n.noticeTitle,
                    style: text.titleMedium?.copyWith(
                      color: _urgent ? scheme.onErrorContainer : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.notice(notice),
                    style: TextStyle(
                      color: _urgent ? scheme.onErrorContainer : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.noticeNotDiagnosis,
                    style: text.bodySmall?.copyWith(
                      color: _urgent ? scheme.onErrorContainer : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PmsCard extends ConsumerWidget {
  const _PmsCard({required this.report});

  final PmsReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final types = ref.watch(symptomTypesProvider).value ?? const [];
    String name(String code) {
      for (final t in types) {
        if (t.code == code) return l10n.symptom(t);
      }
      return code == 'low_mood' ? l10n.symptom_low_mood : code;
    }

    final pmdd = report.pattern == PmsPattern.pmddLike;
    return Card(
      key: const Key('pmsCard'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pmsTitle, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              pmdd
                  ? l10n.pmsPmddPattern(
                      report.cyclesSymptomatic,
                      report.cyclesAnalyzed,
                    )
                  : l10n.pmsPattern(
                      report.cyclesSymptomatic,
                      report.cyclesAnalyzed,
                    ),
            ),
            if (report.topSymptoms.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.pmsTopSymptoms(report.topSymptoms.map(name).join(', ')),
              ),
            ],
            const SizedBox(height: 12),
            Chip(
              avatar: const Icon(Icons.insights_outlined, size: 18),
              label: Text(l10n.confidence(report.confidence)),
            ),
            const SizedBox(height: 8),
            Text(l10n.pmsHowMeasured, style: text.bodySmall),
            Text(l10n.noticeNotDiagnosis, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
