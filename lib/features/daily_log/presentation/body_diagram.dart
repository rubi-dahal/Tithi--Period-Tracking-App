import 'package:material_ui/material_ui.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';

/// Region shapes on a 200 × 400 canvas. On the front view the person's left
/// is on the viewer's right, as on a medical diagram.
abstract final class BodyShapes {
  static const Size canvas = Size(200, 400);

  static Path region(BodyRegion r) => switch (r) {
    BodyRegion.head =>
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(100, 40), radius: 28)),
    BodyRegion.chest => _rr(62, 78, 138, 140),
    BodyRegion.upperAbdomen => _rr(66, 140, 134, 180),
    BodyRegion.lowerAbdomenRight => _rr(66, 180, 88, 215),
    BodyRegion.lowerAbdomenCenter => _rr(88, 180, 112, 215),
    BodyRegion.lowerAbdomenLeft => _rr(112, 180, 134, 215),
    BodyRegion.pelvis => _rr(70, 215, 130, 245),
    BodyRegion.thighs => _rr(66, 245, 134, 320),
    BodyRegion.upperBack => _rr(62, 78, 138, 150),
    BodyRegion.lowerBack => _rr(66, 150, 134, 215),
    BodyRegion.buttocks => _rr(68, 215, 132, 258),
    BodyRegion.legs => _rr(66, 258, 134, 390),
  };

  /// Non-interactive outline: head, torso, arms, legs.
  static Path silhouette() => Path()
    ..addOval(Rect.fromCircle(center: const Offset(100, 40), radius: 28))
    ..addRRect(RRect.fromLTRBR(58, 74, 142, 250, const Radius.circular(26)))
    ..addRRect(RRect.fromLTRBR(30, 82, 56, 230, const Radius.circular(13)))
    ..addRRect(RRect.fromLTRBR(144, 82, 170, 230, const Radius.circular(13)))
    ..addRRect(RRect.fromLTRBR(64, 240, 98, 392, const Radius.circular(16)))
    ..addRRect(RRect.fromLTRBR(102, 240, 136, 392, const Radius.circular(16)));

  static List<BodyRegion> regionsFor(BodySide side) => [
    for (final r in BodyRegion.values)
      if (r.side == side) r,
  ];

  /// The region of [side] under a point given in canvas coordinates.
  static BodyRegion? hitTest(BodySide side, Offset canvasPoint) {
    for (final r in regionsFor(side)) {
      if (region(r).contains(canvasPoint)) return r;
    }
    return null;
  }

  static Path _rr(double l, double t, double r, double b) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, r, b, const Radius.circular(10)));
}

/// Draws the body with logged pain shaded by intensity and the selected
/// region outlined. Tapping a region calls [onRegionTap].
class BodyDiagram extends StatelessWidget {
  const BodyDiagram({
    required this.side,
    required this.intensities,
    required this.selected,
    required this.onRegionTap,
    super.key,
  });

  final BodySide side;
  final Map<BodyRegion, int> intensities;
  final BodyRegion? selected;
  final ValueChanged<BodyRegion> onRegionTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: BodyShapes.canvas.width / BodyShapes.canvas.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / BodyShapes.canvas.width;
          return GestureDetector(
            onTapUp: (d) {
              final hit = BodyShapes.hitTest(side, d.localPosition / scale);
              if (hit != null) onRegionTap(hit);
            },
            child: CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: _BodyPainter(
                side: side,
                scale: scale,
                intensities: intensities,
                selected: selected,
                body: scheme.surfaceContainerHighest,
                outline: scheme.outline,
                pain: scheme.secondary,
                selection: scheme.primary,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter({
    required this.side,
    required this.scale,
    required this.intensities,
    required this.selected,
    required this.body,
    required this.outline,
    required this.pain,
    required this.selection,
  });

  final BodySide side;
  final double scale;
  final Map<BodyRegion, int> intensities;
  final BodyRegion? selected;
  final Color body;
  final Color outline;
  final Color pain;
  final Color selection;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(scale)
      ..drawPath(BodyShapes.silhouette(), Paint()..color = body);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / scale
      ..color = outline.withValues(alpha: 0.6);
    for (final r in BodyShapes.regionsFor(side)) {
      final path = BodyShapes.region(r);
      final level = intensities[r];
      if (level != null) {
        canvas.drawPath(
          path,
          Paint()..color = pain.withValues(alpha: 0.25 + 0.07 * level),
        );
      }
      canvas.drawPath(path, stroke);
      if (r == selected) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3 / scale
            ..color = selection,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.side != side ||
      old.scale != scale ||
      old.selected != selected ||
      old.intensities != intensities ||
      old.body != body;
}
