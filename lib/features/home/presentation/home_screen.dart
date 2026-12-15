import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';

/// Phase 1 home: proves the encrypted data layer works end to end.
/// The full home (moon visual, phase, tips) replaces it in Phase 3.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cycles = ref.watch(cyclesProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tithi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: theme.colorScheme.primary,
                      semanticLabel: 'Encrypted',
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Your data stays on this device, encrypted. '
                        'No account, no ads, no trackers.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            switch (cycles) {
              AsyncData(:final value) => _CycleSummary(cycles: value),
              AsyncError() => const Text('Could not load your history.'),
              _ => const Center(child: CircularProgressIndicator()),
            },
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('logPeriodToday'),
              onPressed: () => _logPeriodToday(context, ref),
              icon: const Icon(Icons.water_drop_outlined),
              label: const Text('My period started today'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logPeriodToday(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final today = ref.read(todayProvider);
    // Replace any message still showing so feedback is immediate.
    void show(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    try {
      await ref.read(cycleRepositoryProvider).add(Cycle(startDate: today));
      show('Period start saved');
    } on DuplicateCycleException {
      show('Already logged for today');
    }
  }
}

class _CycleSummary extends StatelessWidget {
  const _CycleSummary({required this.cycles});

  final List<Cycle> cycles;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (cycles.isEmpty) {
      return Text(
        'No periods logged yet.',
        style: text.titleMedium,
        key: const Key('cycleSummary'),
      );
    }
    final latest = cycles.last;
    return Column(
      key: const Key('cycleSummary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${cycles.length} period${cycles.length == 1 ? '' : 's'} logged',
          style: text.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Latest start: ${latest.startDate.toIso()}',
          style: text.bodyLarge,
        ),
      ],
    );
  }
}
