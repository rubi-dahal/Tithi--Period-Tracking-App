import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/theme/tithi_theme.dart';

/// Shown when the encrypted database cannot be opened. It never shows error
/// details (they could contain file paths); it explains and offers a reset.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({
    required this.keyLost,
    required this.onStartFresh,
    super.key,
  });

  /// True when the data exists but its key is gone, so it can never be read.
  final bool keyLost;
  final Future<void> Function() onStartFresh;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TithiTheme.light(),
      darkTheme: TithiTheme.dark(),
      home: _StartupErrorScreen(keyLost: keyLost, onStartFresh: onStartFresh),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({
    required this.keyLost,
    required this.onStartFresh,
  });

  final bool keyLost;
  final Future<void> Function() onStartFresh;

  Future<void> _confirmAndReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start fresh?'),
        content: const Text(
          'This permanently deletes the data stored in Tithi on this phone. '
          'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmStartFresh'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete and start fresh'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await onStartFresh();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Text('Tithi could not open your data', style: text.headlineSmall),
            const SizedBox(height: 16),
            Text(
              keyLost
                  ? 'Your data is encrypted with a key that is kept only on '
                        'the phone where it was created. That key is no longer '
                        'available, so this data cannot be read. If you have a '
                        'Tithi backup file, you can restore it after starting '
                        'fresh.'
                  : 'Something went wrong while opening your encrypted data. '
                        'Try closing and reopening Tithi. If it keeps happening, '
                        'you can start fresh.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              key: const Key('startFresh'),
              onPressed: () => _confirmAndReset(context),
              child: const Text('Start fresh'),
            ),
          ],
        ),
      ),
    );
  }
}
