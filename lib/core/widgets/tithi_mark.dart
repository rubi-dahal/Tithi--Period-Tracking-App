import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';

/// Tithi's mark, "Crescent Bloom": a crescent moon (tithi means lunar day)
/// cradling a five-petal blossom. The same geometry draws the launcher icon,
/// the splash and the notification icon (see tool/gen_tokens.py), so they
/// always match.
///
/// Coordinates are in a 100 × 100 box; the mark itself spans about
/// (20, 22) to (80, 82).
abstract final class TithiMarkGeometry {
  /// Outer and inner circles of the crescent.
  static const Offset moonCentre = Offset(50, 52);
  static const double moonRadius = 30;
  static const Offset biteCentre = Offset(63, 41);
  static const double biteRadius = 25;

  /// The blossom: five petals around [bloomCentre].
  static const Offset bloomCentre = Offset(61, 41);
  static const double petalOffset = 6.3;
  static const double petalHalfWidth = 4.4;
  static const double petalHalfLength = 6.6;
  static const int petals = 5;
  static const double heartRadius = 2.6;

  /// The visible middle of the mark, and its size, for centring it.
  static const Offset centre = Offset(50, 52);
  static const double extent = 60;

  static Path crescent() => Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: moonCentre, radius: moonRadius)),
    Path()..addOval(Rect.fromCircle(center: biteCentre, radius: biteRadius)),
  );

  /// The petals with the small round heart cut out of the middle.
  static Path bloom() {
    var all = Path();
    for (var i = 0; i < petals; i++) {
      final angle = i * 2 * math.pi / petals;
      final petal = Path()
        ..addOval(
          Rect.fromCenter(
            center: const Offset(0, -petalOffset),
            width: petalHalfWidth * 2,
            height: petalHalfLength * 2,
          ),
        );
      final m = Matrix4.identity()
        ..translateByDouble(bloomCentre.dx, bloomCentre.dy, 0, 1)
        ..rotateZ(angle);
      all = Path.combine(PathOperation.union, all, petal.transform(m.storage));
    }
    return Path.combine(
      PathOperation.difference,
      all,
      Path()
        ..addOval(Rect.fromCircle(center: bloomCentre, radius: heartRadius)),
    );
  }
}

/// Draws the mark into a [size] box: the crescent in [moon], the blossom in
/// [bloom]. With [background], it sits on a circle of that colour (as the
/// launcher icon does), scaled down to the icon's safe zone.
class TithiMarkPainter extends CustomPainter {
  const TithiMarkPainter({
    required this.moon,
    required this.bloom,
    this.background,
  });

  final Color moon;
  final Color bloom;
  final Color? background;

  /// The mark's width as a share of the box: full when bare, within the
  /// adaptive icon's safe zone on a background.
  static const double bareScale = 0.96;
  static const double iconScale = 0.6;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final c = size.center(Offset.zero);
    if (background != null) {
      canvas.drawCircle(c, side / 2, Paint()..color = background!);
    }
    final markSide = side * (background == null ? bareScale : iconScale);
    final scale = markSide / TithiMarkGeometry.extent;
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..scale(scale)
      ..translate(-TithiMarkGeometry.centre.dx, -TithiMarkGeometry.centre.dy)
      ..drawPath(
        TithiMarkGeometry.crescent(),
        Paint()
          ..color = moon
          ..isAntiAlias = true,
      )
      ..drawPath(
        TithiMarkGeometry.bloom(),
        Paint()
          ..color = bloom
          ..isAntiAlias = true,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(TithiMarkPainter old) =>
      old.moon != moon || old.bloom != bloom || old.background != background;
}

/// The in-app header mark, in the current palette: a deep tone for the
/// moon (light in dark mode) and the mid tone of the same hue for the
/// blossom.
class TithiMark extends StatelessWidget {
  const TithiMark({this.size = 40, this.semanticLabel, super.key});

  final double size;

  /// Read by screen readers; null hides the mark from them (decorative).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final light = scheme.brightness == Brightness.light;
    final mark = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: TithiMarkPainter(
          moon: light ? scheme.primary : scheme.primaryFixed,
          bloom: theme.extension<PhaseStyle>()?.soft ?? scheme.primaryFixedDim,
        ),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: mark)
        : Semantics(label: semanticLabel, image: true, child: mark);
  }
}
