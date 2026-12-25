import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_word.dart';

/// The `m` as dots that breathe out into a sphere and back, then round the app.
class BreathingDots extends CustomPainter {
  BreathingDots({
    required this.flame,
    required this.breath,
    required this.solid,
    required this.turn,
    required this.open,
  });

  final Color flame;

  /// 0 is the `m`, 1 the full sphere.
  final double breath;

  /// How far the dots have grown into the whole `m`, 0 to 1.
  final double solid;

  /// How far the sphere has turned, in radians.
  final double turn;

  /// How far the next breath has opened onto the app, 0 to 1.
  final double open;

  /// Between dots, in wordmark units, and the dot that leaves no gap.
  static const double _spacing = 21;
  static const double _gapless = _spacing * 1.4;

  /// The sphere's radius, as a share of the screen's short side.
  static const double _sphere = 0.36;

  /// A dot's radius in the `m`, and at the sphere's back and front, in pixels.
  static const double _inWord = 1.7;
  static const double _far = 1.3;
  static const double _near = 4.2;

  /// How faint a dot is at the back of the sphere.
  static const double _faint = 0.45;

  /// How far the sphere leans towards the viewer, in radians.
  static const double _lean = 0.35;

  /// Dots per band when pairing the `m` with the sphere, so few paths cross.
  static const int _band = 14;

  static final Path _m = manoWordmarkM();
  static final List<Offset> _word = _fill();
  static final List<(double, double, double)> _globe = _spread(_word.length);

  /// A honeycomb of points inside the `m`, top row first.
  static List<Offset> _fill() {
    final bounds = _m.getBounds();
    const row = _spacing * 0.866;
    return [
      for (var j = 0; j * row <= bounds.height; j++)
        for (var i = 0; i * _spacing <= bounds.width; i++)
          if (bounds.topLeft +
                  Offset((i + j % 2 / 2) * _spacing, (j + 0.5) * row)
              case final point when _m.contains(point))
            point,
    ];
  }

  /// [count] points spread evenly on a unit sphere, top first.
  static List<(double, double, double)> _spread(int count) {
    final golden = math.pi * (3 - math.sqrt(5));
    final points = [
      for (var i = 0; i < count; i++)
        () {
          final y = -1 + 2 * (i + 0.5) / count;
          final around = math.sqrt(1 - y * y);
          return (
            math.cos(i * golden) * around,
            y,
            math.sin(i * golden) * around,
          );
        }(),
    ];
    return [
      for (var i = 0; i < count; i += _band)
        ...points.sublist(i, math.min(count, i + _band))
          ..sort((a, b) => a.$1.compareTo(b.$1)),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final centre = size.center(Offset.zero);
    final place = OpeningWord.boundsOn(size, letters: 0);
    final scale = place.height / kManoWordmarkSize.height;
    final hole = open * size.bottomRight(Offset.zero).distance / 2 * 1.03;

    final ground = Paint()..color = flame;
    if (hole <= 0) {
      canvas.drawRect(Offset.zero & size, ground);
    } else {
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(Rect.fromCircle(center: centre, radius: hole)),
        ground,
      );
    }

    canvas.save();
    if (solid > 0) {
      final m = _m.transform(
        (Matrix4.translationValues(
          place.left,
          place.top,
          0,
        )..scaleByDouble(scale, scale, 1, 1)).storage,
      );
      if (solid >= 1) {
        canvas
          ..drawPath(m, Paint()..color = Colors.white)
          ..restore();
        return;
      }
      // Dots only outgrow each other while they are the m.
      if (breath < 0.01) canvas.clipPath(m);
    }

    final radius = size.shortestSide * _sphere;
    // Leaves the m for the rim of the hole early, then rides it off screen.
    final ride = (open * 2.5).clamp(0.0, 1.0);
    final paint = Paint();
    for (var i = 0; i < _word.length; i++) {
      final (x, y, z) = _turned(_globe[i]);
      final inWord = place.topLeft + _word[i] * scale;
      final direction = Offset(x, y);
      var at = Offset.lerp(inWord, centre + direction * radius, breath)!;
      at = Offset.lerp(at, centre + direction * hole, ride)!;

      final depth = (z + 1) / 2;
      final round = math.max(breath, ride);
      final dot = lerpDouble(_inWord, lerpDouble(_far, _near, depth), round)!;
      final alpha = lerpDouble(1, lerpDouble(_faint, 1, depth), round)!;
      final inside = (at - centre).distance < hole;
      paint.color = (inside ? flame : Colors.white).withValues(
        alpha: inside ? alpha * (1 - open * open) : alpha,
      );
      canvas.drawCircle(at, lerpDouble(dot, _gapless * scale, solid)!, paint);
    }
    canvas.restore();
  }

  /// [point] once the sphere has leaned and turned.
  (double, double, double) _turned((double, double, double) point) {
    final (x, y, z) = point;
    final (sin, cos) = (math.sin(turn), math.cos(turn));
    final (turnedX, turnedZ) = (x * cos + z * sin, z * cos - x * sin);
    final (leanSin, leanCos) = (math.sin(_lean), math.cos(_lean));
    return (
      turnedX,
      y * leanCos - turnedZ * leanSin,
      turnedZ * leanCos + y * leanSin,
    );
  }

  @override
  bool shouldRepaint(BreathingDots old) =>
      old.flame != flame ||
      old.breath != breath ||
      old.solid != solid ||
      old.turn != turn ||
      old.open != open;
}
