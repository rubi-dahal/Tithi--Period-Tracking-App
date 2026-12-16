import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/app_environment.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/security/data/device_security.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

enum LockStatus {
  /// Settings are still loading: nothing of the app is shown yet.
  checking,

  /// The lock screen covers the app.
  locked,

  unlocked,
}

final lockStoreProvider = Provider<LockStore>(
  (ref) => LockStore(
    ref.watch(secretStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);

final biometricGatewayProvider = Provider<BiometricGateway>(
  (ref) => LocalAuthBiometricGateway(),
);

final privacyPlatformProvider = Provider<PrivacyPlatform>(
  (ref) => const ChannelPrivacyPlatform(),
);

final appLockProvider = NotifierProvider<AppLockController, LockStatus>(
  AppLockController.new,
);

/// Decides when the app is locked.
///
/// - On start: locked if the lock is on (and a PIN is stored).
/// - In the background: the time is noted; coming back after
///   [AppSettings.autoLockSeconds] or more locks it again. "Immediately"
///   (0) locks as soon as the app leaves the screen.
/// - While Tithi itself opens a system screen (file picker, share sheet,
///   fingerprint prompt), leaving and coming back does not count.
class AppLockController extends Notifier<LockStatus> {
  AppSettings? _settings;
  bool _lockOn = false;
  DateTime? _leftAt;
  int _suspended = 0;

  @override
  LockStatus build() {
    ref.listen(settingsProvider, (_, next) {
      if (next.hasError) {
        // Nothing can be shown without settings anyway; do not trap the
        // user behind a lock that cannot be checked.
        state = LockStatus.unlocked;
      } else if (next.value != null) {
        _apply(next.value!);
      }
    });
    final current = ref.read(settingsProvider).value;
    if (current != null) Future.microtask(() => _apply(current));
    return LockStatus.checking;
  }

  Future<void> _apply(AppSettings settings) async {
    _settings = settings;
    final wanted = settings.lockType != LockType.none;
    _lockOn = wanted && await ref.read(lockStoreProvider).hasPin();
    if (state == LockStatus.checking) {
      state = _lockOn ? LockStatus.locked : LockStatus.unlocked;
    } else if (!_lockOn) {
      state = LockStatus.unlocked;
    }
  }

  bool get lockOn => _lockOn;

  /// The app left the screen (home button, task switcher, screen off).
  void appLeft() {
    if (!_lockOn || _suspended > 0 || state != LockStatus.unlocked) return;
    // Coming back also passes through "hidden": keep the first time, or the
    // trip away would always look zero seconds long.
    _leftAt ??= ref.read(clockProvider).now();
    if ((_settings?.autoLockSeconds ?? 0) == 0) state = LockStatus.locked;
  }

  /// The app is back on screen.
  void appReturned() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (!_lockOn || _suspended > 0 || leftAt == null) return;
    final away = ref.read(clockProvider).now().difference(leftAt);
    if (away.inSeconds >= (_settings?.autoLockSeconds ?? 0)) {
      state = LockStatus.locked;
    }
  }

  /// Called by the lock screen after a correct PIN or fingerprint.
  void unlock() => state = LockStatus.unlocked;

  /// Runs [action], which opens a system screen, without that trip away
  /// counting towards the auto-lock.
  Future<T> whileAway<T>(Future<T> Function() action) async {
    _suspended++;
    try {
      return await action();
    } finally {
      _suspended--;
      _leftAt = null;
    }
  }
}
