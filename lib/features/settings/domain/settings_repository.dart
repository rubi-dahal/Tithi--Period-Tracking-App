import 'package:tithi/features/settings/domain/app_settings.dart';

abstract interface class SettingsRepository {
  /// Current settings; emits again whenever they change.
  Stream<AppSettings> watch();

  Future<AppSettings> get();

  /// Validates and saves. Throws [ArgumentError] for out-of-range values.
  Future<void> save(AppSettings settings);
}
