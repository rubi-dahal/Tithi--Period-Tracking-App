import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/motion/motion.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/moon_phase.dart';
import 'package:tithi/features/calendar/presentation/period_editor_page.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/late_period.dart';
import 'package:tithi/features/cycle_engine/domain/period_editor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/data_export/presentation/partner_share_screen.dart'
    show neutralPhase;
import 'package:tithi/features/home/domain/next_action.dart';
import 'package:tithi/features/medications/domain/medication.dart';

/// "Is your period here?" for today, or null. Recomputed with the cycle,
/// the snooze and the medications.
final lateCheckProvider = Provider<LateCheck?>((ref) {
  final snapshot = ref.watch(cycleSnapshotProvider).value;
  final settings = ref.watch(settingsProvider).value;
  final medications = ref.watch(activeMedicationsProvider).value ?? const [];
  if (snapshot == null || settings == null) return null;
  return LatePeriod.check(
    snapshot,
    graceDays: ref.watch(modeRulesProvider).lateGraceDays,
    snoozedUntil: settings.lateSnoozedUntil,
    hormonal: LatePeriod.onHormonalContraception(medications),
  );
});

/// The Today card's suggestion ([NextActions.pick]).
final nextActionProvider = Provider<NextAction?>((ref) {
  final snapshot = ref.watch(cycleSnapshotProvider).value;
  if (snapshot == null) return null;
  final today = ref.watch(todayProvider);
  return NextActions.pick(
    snapshot: snapshot,
    late: ref.watch(lateCheckProvider),
    loggedToday: ref.watch(dayLogProvider(today)).value != null,
    medications: ref.watch(activeMedicationsProvider).value ?? const [],
    markedToday: {
      for (final d
          in ref.watch(dosesTodayProvider).value ?? const <MedicationLog>[])
        d.medicationId,
    },
    today: today,
  );
});

/// The one card under the greeting: cycle day, phase (moon and words) and
/// the single next thing to do. Neutral words in discreet mode.
class TodayCard extends ConsumerWidget {
  const TodayCard({required this.snapshot, super.key});

  final CycleSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final discreet = ref.watch(
      settingsProvider.select((s) => s.value?.discreetMode ?? false),
    );
    final action = ref.watch(nextActionProvider);
    final day = snapshot.cycleDay;
    final phase = snapshot.phase;
    final phaseName = phase == null
        ? null
        : discreet
        ? neutralPhase(l10n, phase)
        : l10n.phase(phase);
    final motion = reduceMotion(context)
        ? Duration.zero
        : TithiTokens.motionMedium;

    return Card(
      key: const Key('todayCard'),
      // Each part is read on its own: the moon, the step, its buttons.
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.all(TithiTokens.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (day != null)
              Row(
                children: [
                  _Moon(
                    fraction: snapshot.moonFraction ?? 0,
                    semanticLabel: phaseName == null
                        ? null
                        : l10n.moonSemantics(day, phaseName),
                  ),
                  const SizedBox(width: TithiTokens.space4),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.cycleDay(day),
                            key: const Key('todayDay'),
                            style: text.headlineMedium,
                          ),
                          if (phaseName != null)
                            Text(
                              phaseName,
                              key: const Key('todayPhase'),
                              style: text.titleMedium?.copyWith(
                                color: Theme.of(context)
                                    .extension<PhaseStyle>()!
                                    .toneOf(phase!),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(l10n.todayCardLabel, style: text.titleLarge),
            const SizedBox(height: TithiTokens.space4),
            Divider(color: scheme.outlineVariant, height: 1),
            const SizedBox(height: TithiTokens.space4),
            AnimatedSwitcher(
              duration: motion,
              switchInCurve: TithiTokens.motionCurve,
              child: action == null
                  ? const SizedBox.shrink()
                  : KeyedSubtree(
                      key: ValueKey(action),
                      child: _ActionView(
                        action: action,
                        discreet: discreet,
                        snapshot: snapshot,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The moon, waxing gently into today's shape when the card appears (not
/// when motion is reduced).
class _Moon extends StatelessWidget {
  const _Moon({required this.fraction, this.semanticLabel});

  final double fraction;
  final String? semanticLabel;

  static const _drift = Duration(milliseconds: 1600);

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: still ? fraction : (fraction - 0.08).clamp(0, 1),
        end: fraction,
      ),
      duration: still ? Duration.zero : _drift,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => MoonPhase(
        key: const Key('moon'),
        fraction: value,
        size: 72,
        semanticLabel: semanticLabel,
      ),
    );
  }
}

class _ActionView extends ConsumerWidget {
  const _ActionView({
    required this.action,
    required this.discreet,
    required this.snapshot,
  });

  final NextAction action;
  final bool discreet;
  final CycleSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final logged = ref.watch(dayLogProvider(today)).value != null;
    Widget logLink() => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const Key('logToday'),
        onPressed: () => context.push(Routes.log(today)),
        icon: Icon(logged ? Icons.edit_outlined : Icons.add),
        label: Text(logged ? l10n.todayLoggedLink : l10n.homeLogToday),
      ),
    );

    return switch (action) {
      StartTracking() => _Step(
        key: const Key('todayNew'),
        title: l10n.todayNewTitle,
        body: discreet ? l10n.todayNewBodyDiscreet : l10n.todayNewBody,
        primary: FilledButton.icon(
          key: const Key('todayAddPeriod'),
          onPressed: () => context.go(Routes.calendar),
          icon: const Icon(Icons.add),
          label: Text(
            discreet ? l10n.todayNewButtonDiscreet : l10n.todayNewButton,
          ),
        ),
        footer: logLink(),
      ),
      ConfirmLate(:final check) => _LateStep(
        check: check,
        discreet: discreet,
        footer: logLink(),
      ),
      LogToday(logged: false) => _Step(
        key: const Key('todayLog'),
        title: l10n.todayLogTitle,
        body:
            snapshot.status == EngineStatus.paused ||
                snapshot.status == EngineStatus.notPredicting
            ? l10n.todayPausedBody
            : discreet
            ? l10n.todayLogBodyDiscreet
            : l10n.todayLogBody,
        primary: FilledButton.icon(
          key: const Key('logToday'),
          onPressed: () => context.push(Routes.log(today)),
          icon: const Icon(Icons.add),
          label: Text(l10n.homeLogToday),
        ),
      ),
      LogToday(logged: true) => _Step(
        key: const Key('todayLogged'),
        title: l10n.todayLogTitle,
        body: l10n.todayPausedBody,
        primary: OutlinedButton.icon(
          key: const Key('logToday'),
          onPressed: () => context.push(Routes.log(today)),
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.todayLoggedLink),
        ),
      ),
      TakeMedication(:final medication) => _Step(
        key: const Key('todayMedication'),
        title: discreet
            ? l10n.todayMedTitleDiscreet
            : l10n.todayMedTitle(medication.name),
        primary: FilledButton.icon(
          key: const Key('todayMedTaken'),
          onPressed: () => _markTaken(context, ref, medication),
          icon: const Icon(Icons.check),
          label: Text(l10n.todayMedTaken),
        ),
        footer: logLink(),
      ),
      PhaseTip(:final phase) => _Step(
        key: const Key('todayTip'),
        title: l10n.homeTipTitle,
        body: discreet ? l10n.todayTipDiscreet : l10n.tips(phase).first.$2,
        footer: logLink(),
      ),
    };
  }

  Future<void> _markTaken(
    BuildContext context,
    WidgetRef ref,
    Medication medication,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.todayMedDone;
    unawaited(ref.read(hapticsProvider).tap());
    await ref
        .read(medicationRepositoryProvider)
        .logDose(
          MedicationLog(
            medicationId: medication.id!,
            date: ref.read(todayProvider),
            status: DoseStatus.taken,
            takenAt: ref.read(clockProvider).now(),
          ),
        );
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }
}

/// A title, an optional body, one main button and an optional quiet link.
class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    this.body,
    this.primary,
    this.footer,
    super.key,
  });

  final String title;
  final String? body;
  final Widget? primary;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.titleMedium),
        if (body != null) ...[
          const SizedBox(height: TithiTokens.space1),
          Text(body!),
        ],
        if (primary != null) ...[
          const SizedBox(height: TithiTokens.space3),
          primary!,
        ],
        if (footer != null) ...[
          const SizedBox(height: TithiTokens.space1),
          footer!,
        ],
      ],
    );
  }
}

/// "Is your period here?" with its four answers, and the calm info card
/// once the period is several days late.
class _LateStep extends ConsumerStatefulWidget {
  const _LateStep({
    required this.check,
    required this.discreet,
    required this.footer,
  });

  final LateCheck check;
  final bool discreet;
  final Widget footer;

  @override
  ConsumerState<_LateStep> createState() => _LateStepState();
}

class _LateStepState extends ConsumerState<_LateStep> {
  bool _busy = false;

  /// In discreet mode the info stays folded until asked for.
  bool _infoOpen = false;

  Future<void> _snooze(LocalDate until, String message) async {
    final messenger = ScaffoldMessenger.of(context);
    final settings = ref.read(settingsProvider).value;
    if (settings == null) return;
    await ref
        .read(settingsRepositoryProvider)
        .save(settings.copyWith(lateSnoozedUntil: until));
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Saves a period starting today through the same rules as the calendar.
  /// Anything that needs a decision (an overlap) opens the period editor.
  Future<void> _startedToday() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.lateSaved;
    try {
      unawaited(ref.read(hapticsProvider).tap());
      final today = ref.read(todayProvider);
      final cycles = await ref.read(cycleRepositoryProvider).getAll();
      final draft = PeriodDraft(start: today);
      final check = PeriodEditor.check(draft, existing: cycles, today: today);
      if (check is PeriodValid && check.overlaps.isEmpty) {
        final plan = PeriodEditor.plan(
          draft,
          check,
          existing: cycles,
          bleedingDays: const {},
          today: today,
        );
        await ref.read(periodServiceProvider).save(plan);
        messenger.showSnackBar(SnackBar(content: Text(saved)));
      } else if (mounted) {
        await _openEditor(today);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openEditor(LocalDate start) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.lateSaved;
    final result = await openPeriodEditor(context, start: start, ongoing: true);
    if (result == PeriodEditResult.saved) {
      unawaited(ref.read(hapticsProvider).tap());
      messenger.showSnackBar(SnackBar(content: Text(saved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final check = widget.check;
    final discreet = widget.discreet;
    final today = ref.watch(todayProvider);
    final latest = ref
        .watch(cyclesProvider)
        .value
        ?.fold<Cycle?>(
          null,
          (a, c) => a == null || c.startDate.isAfter(a.startDate) ? c : a,
        );
    // "Earlier" means after the last period began, and before today.
    final earliest = latest?.startDate.addDays(1);
    final canPickEarlier = earliest == null || earliest.isBefore(today);

    return Column(
      key: const Key('lateCard'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          discreet ? l10n.lateAskTitleDiscreet : l10n.lateAskTitle,
          style: text.titleMedium,
        ),
        const SizedBox(height: TithiTokens.space1),
        Text(
          discreet
              ? l10n.lateAskBodyDiscreet(check.daysLate)
              : l10n.lateAskBody(check.daysLate),
        ),
        const SizedBox(height: TithiTokens.space3),
        FilledButton.icon(
          key: const Key('lateYesToday'),
          onPressed: _busy ? null : _startedToday,
          icon: const Icon(Icons.check),
          label: Text(l10n.lateYesToday),
        ),
        if (canPickEarlier) ...[
          const SizedBox(height: TithiTokens.space2),
          OutlinedButton.icon(
            key: const Key('lateYesEarlier'),
            onPressed: _busy ? null : () => _openEditor(today.addDays(-1)),
            icon: const Icon(Icons.event_outlined),
            label: Text(l10n.lateYesEarlier),
          ),
        ],
        const SizedBox(height: TithiTokens.space1),
        Wrap(
          spacing: TithiTokens.space2,
          children: [
            TextButton(
              key: const Key('lateNotYet'),
              onPressed: () =>
                  _snooze(LatePeriod.notYet(today), l10n.lateNotYetDone),
              child: Text(l10n.lateNotYet),
            ),
            TextButton(
              key: const Key('lateTomorrow'),
              onPressed: () =>
                  _snooze(LatePeriod.tomorrow(today), l10n.lateTomorrowDone),
              child: Text(l10n.lateTomorrow),
            ),
          ],
        ),
        if (check.showInfo) ...[
          const SizedBox(height: TithiTokens.space2),
          if (discreet && !_infoOpen)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('lateInfoShow'),
                onPressed: () => setState(() => _infoOpen = true),
                child: Text(l10n.lateInfoShow),
              ),
            )
          else
            DecoratedBox(
              key: const Key('lateInfo'),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(TithiTokens.radiusField),
              ),
              child: Padding(
                padding: const EdgeInsets.all(TithiTokens.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.lateInfoTitle, style: text.titleSmall),
                    const SizedBox(height: TithiTokens.space1),
                    Text(l10n.lateInfoBody),
                    const SizedBox(height: TithiTokens.space2),
                    TextButton.icon(
                      key: const Key('lateInfoAsk'),
                      onPressed: () => context.push('${Routes.ask}?q=late'),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text(l10n.lateInfoAsk),
                    ),
                  ],
                ),
              ),
            ),
        ],
        widget.footer,
      ],
    );
  }
}
