import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A moon whose lit part follows the cycle: [fraction] 0 is a new moon
/// (period start), 0.5 a full moon (around ovulation), 1 a new moon again.
/// Drawn in code, so it is sharp at any size and follows the theme.
class MoonPhase extends StatelessWidget {
  const MoonPhase({
    required this.fraction,
    required this.size,
    this.semanticLabel,
    this.child,
    super.key,
  });

  final double fraction;
  final double size;
  final String? semanticLabel;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: MoonPainter(
            fraction: fraction,
            litColor: isDark
                ? scheme.inverseSurface
                : scheme.surfaceContainerLowest,
            darkColor: isDark ? scheme.surfaceContainerHighest : scheme.primary,
            glowColor: scheme.primary.withValues(alpha: isDark ? 0.30 : 0.18),
          ),
          child: child == null ? null : Center(child: child),
        ),
      ),
    );
  }
}

class MoonPainter extends CustomPainter {
  MoonPainter({
    required double fraction,
    required this.litColor,
    required this.darkColor,
    required this.glowColor,
  }) : fraction = fraction.clamp(0.0, 1.0);

  final double fraction;
  final Color litColor;
  final Color darkColor;
  final Color glowColor;

  /// The lit shape for a unit moon (radius [r], centred on [c]).
  ///
  /// The terminator is an ellipse whose half-width is r·|cos(2πf)|. Before
  /// full moon the right half is lit (waxing), after it the left (waning).
  /// Crescents are the lit half minus the ellipse; gibbous phases are the
  /// lit half plus the ellipse.
  static Path litPath(Offset c, double r, double fraction) {
    final f = fraction.clamp(0.0, 1.0);
    final k = math.cos(2 * math.pi * f);
    final waxing = f <= 0.5;
    final circle = Rect.fromCircle(center: c, radius: r);
    final half = Path()
      ..moveTo(c.dx, c.dy - r)
      ..arcTo(circle, -math.pi / 2, waxing ? math.pi : -math.pi, false)
      ..close();
    final ellipse = Path()
      ..addOval(
        Rect.fromCenter(center: c, width: 2 * r * k.abs(), height: 2 * r),
      );
    if (k.abs() < 1e-6) return half;
    return Path.combine(
      k > 0 ? PathOperation.difference : PathOperation.union,
      half,
      ellipse,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.86;
    canvas
      ..drawCircle(
        c,
        r * 1.12,
        Paint()
          ..color = glowColor
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
      )
      ..drawCircle(c, r, Paint()..color = darkColor)
      ..drawPath(litPath(c, r, fraction), Paint()..color = litColor);
  }

  @override
  bool shouldRepaint(MoonPainter old) =>
      old.fraction != fraction ||
      old.litColor != litColor ||
      old.darkColor != darkColor ||
      old.glowColor != glowColor;
}
