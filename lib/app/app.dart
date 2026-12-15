import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_theme.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

class TithiApp extends ConsumerWidget {
  const TithiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      settingsProvider.select(
        (s) => switch (s.value?.themeMode) {
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
          _ => ThemeMode.system,
        },
      ),
    );
    return MaterialApp.router(
      title: 'Tithi',
      debugShowCheckedModeBanner: false,
      theme: TithiTheme.light(),
      darkTheme: TithiTheme.dark(),
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
