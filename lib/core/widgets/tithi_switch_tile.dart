import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/motion/motion.dart';

/// Every on/off switch in Tithi: a [SwitchListTile] that gives a light
/// haptic tap when flipped (unless haptics are off in Settings).
class TithiSwitchTile extends ConsumerWidget {
  const TithiSwitchTile({
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final change = onChanged;
    return SwitchListTile(
      value: value,
      title: title,
      subtitle: subtitle,
      secondary: secondary,
      contentPadding: contentPadding,
      onChanged: change == null
          ? null
          : (on) {
              unawaited(ref.read(hapticsProvider).tap());
              change(on);
            },
    );
  }
}
