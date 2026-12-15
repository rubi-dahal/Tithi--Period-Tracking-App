import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_colors.dart';
import 'package:tithi/core/widgets/moon_phase.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';

/// Today: moon, cycle day and phase, next-period range with confidence and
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
      appBar: AppBar(title: Text(context.longDate(today))),
      body: switch (snapshot) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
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
            if (value.phase != null) _TipsCard(phase: value.phase!),
          ],
        ),
        AsyncError() => Center(child: Text(l10n.homeNoDataBody)),
        _ => const Center(child: CircularProgressIndicator()),
      },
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

Color _phaseColor(BuildContext context, CyclePhase phase) {
  final colors = Theme.of(context).extension<PhaseColors>()!;
  return switch (phase) {
    CyclePhase.menstrual => colors.menstrual,
    CyclePhase.follicular => colors.follicular,
    CyclePhase.ovulatory => colors.ovulatory,
    CyclePhase.luteal => colors.luteal,
  };
}

class _NextPeriodCard extends StatelessWidget {
  const _NextPeriodCard({required this.snapshot});

  final CycleSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final p = snapshot.nextPeriod!;
    final days = snapshot.daysUntilExpected!;
    final why = p.basis.cyclesUsed == 0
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
