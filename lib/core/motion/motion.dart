import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/security/app_lock.dart';

/// Battery saver, read at start and again each time the app comes back to
/// the foreground. False if the phone can't tell.
final powerSaveProvider = FutureProvider<bool>((ref) async {
  try {
    return await ref.watch(privacyPlatformProvider).isPowerSaveMode();
  } on Object {
    return false;
  }
});

/// Applies battery saver to the whole app as "remove animations": with it
/// on, [MediaQuery.disableAnimationsOf] is true everywhere, exactly as when
/// the user turns off animations in Android's accessibility settings. So
/// every animation in Tithi checks one thing: [reduceMotion].
class MotionScope extends ConsumerWidget {
  const MotionScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saver = ref.watch(powerSaveProvider).value ?? false;
    if (!saver) return child;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child,
    );
  }
}

/// True when non-essential animation should stop: the system's "remove
/// animations" setting, or battery saver (see [MotionScope]).
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Page transitions that follow [reduceMotion]: Material's fade-forwards
/// transition, shortened to [TithiTokens.motionMedium] (250 ms), or an
/// instant switch when motion is reduced.
class MotionAwarePageTransitionsBuilder extends PageTransitionsBuilder {
  const MotionAwarePageTransitionsBuilder();

  static const _animated = FadeForwardsPageTransitionsBuilder();

  @override
  Duration get transitionDuration => TithiTokens.motionMedium;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      (context, animation, secondaryAnimation, allowSnapshotting, child) {
        if (reduceMotion(context)) return child;
        return _animated.delegatedTransition!(
          context,
          animation,
          secondaryAnimation,
          allowSnapshotting,
          child,
        );
      };

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduceMotion(context)) return child;
    return _animated.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

/// Light haptic feedback on key moments, unless turned off in Settings.
/// [perform] is the platform call, swapped in tests.
class Haptics {
  const Haptics({required this.enabled, this.perform = _light});

  final bool enabled;
  final Future<void> Function() perform;

  static Future<void> _light() => HapticFeedback.lightImpact();

  /// Saving a log, adding a period, confirming "it started", a switch.
  Future<void> tap() async {
    if (!enabled) return;
    try {
      await perform();
    } on Object {
      // A phone without a vibration motor: nothing to do.
    }
  }
}

final hapticsProvider = Provider<Haptics>(
  (ref) => Haptics(
    enabled: ref.watch(
      settingsProvider.select((s) => s.value?.hapticsEnabled ?? true),
    ),
  ),
);
