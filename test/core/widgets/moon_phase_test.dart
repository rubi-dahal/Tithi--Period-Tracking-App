import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/widgets/moon_phase.dart';

void main() {
  const c = Offset(50, 50);
  const r = 40.0;
  const left = Offset(20, 50);
  const right = Offset(80, 50);

  bool lit(double f, Offset p) => MoonPainter.litPath(c, r, f).contains(p);

  test('new moon is dark everywhere', () {
    expect(lit(0, left), isFalse);
    expect(lit(0, right), isFalse);
    expect(lit(0, c), isFalse);
  });

  test('full moon is lit everywhere inside the disc', () {
    expect(lit(0.5, left), isTrue);
    expect(lit(0.5, right), isTrue);
    expect(lit(0.5, c), isTrue);
  });

  test('first quarter lights the right half only', () {
    expect(lit(0.25, right), isTrue);
    expect(lit(0.25, left), isFalse);
  });

  test('last quarter lights the left half only', () {
    expect(lit(0.75, left), isTrue);
    expect(lit(0.75, right), isFalse);
  });

  test('waxing crescent lights only the right edge', () {
    expect(lit(0.1, const Offset(88, 50)), isTrue);
    expect(lit(0.1, c), isFalse);
    expect(lit(0.1, left), isFalse);
  });

  test('waxing gibbous lights the centre and the right, not the far left', () {
    expect(lit(0.4, c), isTrue);
    expect(lit(0.4, right), isTrue);
    expect(lit(0.4, const Offset(12, 50)), isFalse);
  });

  test('the lit area grows to full and shrinks back', () {
    double area(double f) {
      final path = MoonPainter.litPath(c, r, f);
      var n = 0;
      for (var x = 10.0; x <= 90; x += 2) {
        for (var y = 10.0; y <= 90; y += 2) {
          if (path.contains(Offset(x, y))) n++;
        }
      }
      return n.toDouble();
    }

    final waxing = [0.0, 0.1, 0.2, 0.3, 0.4, 0.5].map(area).toList();
    for (var i = 1; i < waxing.length; i++) {
      expect(waxing[i], greaterThan(waxing[i - 1]));
    }
    final waning = [0.5, 0.6, 0.7, 0.8, 0.9, 1.0].map(area).toList();
    for (var i = 1; i < waning.length; i++) {
      expect(waning[i], lessThan(waning[i - 1]));
    }
  });

  test('fractions outside 0..1 are clamped', () {
    expect(lit(-1, right), isFalse);
    expect(lit(2, right), isFalse);
  });

  test('repaints only when something changed', () {
    MoonPainter p(double f) => MoonPainter(
      fraction: f,
      litColor: Colors.white,
      darkColor: Colors.black,
      glowColor: Colors.grey,
    );
    expect(p(0.3).shouldRepaint(p(0.3)), isFalse);
    expect(p(0.3).shouldRepaint(p(0.4)), isTrue);
  });

  testWidgets('MoonPhase exposes its label to screen readers', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MoonPhase(
            fraction: 0.3,
            size: 80,
            semanticLabel: 'Day 9 of 28',
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Day 9 of 28'), findsOneWidget);
  });
}
