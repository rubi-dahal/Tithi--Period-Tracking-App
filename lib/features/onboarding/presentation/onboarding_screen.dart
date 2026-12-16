import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/moon_phase.dart';
import 'package:tithi/core/widgets/name_field.dart';
import 'package:tithi/core/widgets/stepper_field.dart';
import 'package:tithi/features/onboarding/domain/onboarding_service.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

final onboardingServiceProvider = Provider<OnboardingService>(
  (ref) => OnboardingService(
    settings: ref.watch(settingsRepositoryProvider),
    cycles: ref.watch(cycleRepositoryProvider),
  ),
);

/// Five short pages: welcome, name, last period, cycle length, goal. Every page
/// can be skipped; the router leaves this screen once onboarding is done.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 5;
  final _pages = PageController();
  final _name = TextEditingController();
  int _page = 0;
  LocalDate? _lastPeriod;
  int _cycleLength = AppSettings.defaultCycleLength;
  int _periodLength = AppSettings.defaultPeriodLength;
  LifeStage _lifeStage = LifeStage.track;
  bool _saving = false;

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  void _go(int page) {
    setState(() => _page = page);
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish({bool skipAll = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    final service = ref.read(onboardingServiceProvider);
    try {
      if (skipAll) {
        await service.skip();
      } else {
        await service.complete(
          OnboardingAnswers(
            lastPeriodStart: _lastPeriod,
            cycleLength: _cycleLength,
            periodLength: _periodLength,
            lifeStage: _lifeStage,
            name: _name.text,
          ),
          today: ref.read(todayProvider),
        );
      }
    } finally {
      // On success the router has already left this screen.
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: (_lastPeriod ?? today).toDateTimeUtc(),
      firstDate: today.addDays(-365).toDateTimeUtc(),
      lastDate: today.toDateTimeUtc(),
    );
    if (picked != null) {
      setState(() => _lastPeriod = LocalDate.fromDateTime(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLast = _page == _pageCount - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _welcomePage(context),
                  _namePage(context),
                  _lastPeriodPage(context),
                  _cyclePage(context),
                  _goalPage(context),
                ],
              ),
            ),
            if (_page > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PageDots(count: _pageCount, current: _page),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => _go(_page - 1),
                          child: Text(l10n.actionBack),
                        ),
                        const SizedBox(width: 8),
                        // Takes the rest of the row so a long label (or
                        // large text) wraps instead of overflowing.
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FilledButton(
                              key: Key(
                                isLast ? 'onboardingFinish' : 'onboardingNext',
                              ),
                              onPressed: isLast
                                  ? _finish
                                  : () => _go(_page + 1),
                              child: Text(
                                isLast
                                    ? l10n.onboardingFinish
                                    : l10n.actionNext,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _pageLayout(BuildContext context, List<Widget> children) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
    children: children,
  );

  Widget _welcomePage(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return _pageLayout(context, [
      const Center(child: MoonPhase(fraction: 0.32, size: 120)),
      const SizedBox(height: 24),
      Text(l10n.onboardingWelcomeTitle, style: text.headlineMedium),
      const SizedBox(height: 8),
      Text(l10n.onboardingWelcomeBody, style: text.bodyLarge),
      const SizedBox(height: 24),
      _Bullet(icon: Icons.lock_outline, text: l10n.onboardingPrivacyOnDevice),
      _Bullet(
        icon: Icons.visibility_off_outlined,
        text: l10n.onboardingPrivacyNoAccount,
      ),
      _Bullet(icon: Icons.info_outline, text: l10n.onboardingDisclaimer),
      const SizedBox(height: 32),
      FilledButton(
        key: const Key('onboardingStart'),
        onPressed: () => _go(1),
        child: Text(l10n.onboardingGetStarted),
      ),
      const SizedBox(height: 8),
      TextButton(
        key: const Key('onboardingSkipAll'),
        onPressed: () => _finish(skipAll: true),
        child: Text(l10n.onboardingSkipSetup),
      ),
    ]);
  }

  Widget _namePage(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return _pageLayout(context, [
      Text(l10n.onboardingNameTitle, style: text.headlineSmall),
      const SizedBox(height: 8),
      Text(l10n.onboardingNameHint, style: text.bodyMedium),
      const SizedBox(height: 24),
      NameField(controller: _name, onDone: () => _go(2)),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          key: const Key('onboardingNameSkip'),
          onPressed: () {
            _name.clear();
            _go(2);
          },
          child: Text(l10n.onboardingNameSkip),
        ),
      ),
    ]);
  }

  Widget _lastPeriodPage(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final chosen = _lastPeriod;
    return _pageLayout(context, [
      Text(l10n.onboardingLastPeriodTitle, style: text.headlineSmall),
      const SizedBox(height: 8),
      Text(l10n.onboardingLastPeriodHint, style: text.bodyMedium),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        key: const Key('onboardingPickDate'),
        onPressed: _pickDate,
        icon: const Icon(Icons.calendar_today_outlined),
        label: Text(
          chosen == null ? l10n.onboardingPickDate : context.longDate(chosen),
        ),
      ),
      const SizedBox(height: 12),
      FilterChip(
        key: const Key('onboardingDontRemember'),
        selected: false,
        label: Text(l10n.onboardingDontRemember),
        onSelected: (_) {
          setState(() => _lastPeriod = null);
          _go(3);
        },
      ),
    ]);
  }

  Widget _cyclePage(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return _pageLayout(context, [
      Text(l10n.onboardingCycleTitle, style: text.headlineSmall),
      const SizedBox(height: 8),
      Text(l10n.onboardingCycleHint, style: text.bodyMedium),
      const SizedBox(height: 24),
      DayStepper(
        label: l10n.onboardingCycleLengthLabel,
        value: _cycleLength,
        min: AppSettings.minCycleLength,
        max: AppSettings.maxCycleLength,
        onChanged: (v) => setState(() => _cycleLength = v),
      ),
      const SizedBox(height: 24),
      DayStepper(
        label: l10n.onboardingPeriodLengthLabel,
        value: _periodLength,
        min: AppSettings.minPeriodLength,
        max: AppSettings.maxPeriodLength,
        onChanged: (v) => setState(() => _periodLength = v),
      ),
    ]);
  }

  Widget _goalPage(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return _pageLayout(context, [
      Text(l10n.onboardingGoalTitle, style: text.headlineSmall),
      const SizedBox(height: 8),
      Text(l10n.onboardingGoalHint, style: text.bodyMedium),
      const SizedBox(height: 16),
      RadioGroup<LifeStage>(
        groupValue: _lifeStage,
        onChanged: (v) => setState(() => _lifeStage = v ?? _lifeStage),
        child: Column(
          children: [
            for (final stage in LifeStage.values)
              RadioListTile<LifeStage>(
                key: Key('goal_${stage.name}'),
                value: stage,
                title: Text(l10n.lifeStage(stage)),
              ),
          ],
        ),
      ),
    ]);
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == current ? scheme.primary : scheme.outlineVariant,
              ),
            ),
        ],
      ),
    );
  }
}
