import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../puerta_casa/mark_view.dart';

/// The `m` as a lock: a key turns in its door, then the screen swings open
/// from the middle, one leg on each side.
class LockPainter extends CustomPainter {
  LockPainter({
    required this.view,
    required this.flame,
    required this.keyhole,
    required this.slid,
    required this.turned,
    required this.parted,
    required this.swing,
  });

  final MarkView view;
  final Color flame;

  /// How far the keyhole has opened, 0 to 1.
  final double keyhole;

  /// How far in the key is, 0 to 1.
  final double slid;

  /// How much of its quarter turn the key has made, 0 to 1.
  final double turned;

  /// How far the two halves have sprung apart, 0 to 1.
  final double parted;

  /// The angle each half of the screen has swung by.
  final double swing;

  /// The keyhole, in the middle of the door.
  static const Offset _pivot = Offset(231, 226);

  /// How far each half springs from the middle when the lock gives.
  static const double _spring = 7;

  /// How dark a half is once it is edge-on.
  static const double _shading = 0.35;

  /// How strongly nearness enlarges a half, over its own width.
  static const double _perspective = 0.5;

  static final Path _mark = manoWordmarkM();
  static final Path _left = _half(Rect.fromLTRB(-10, -10, _pivot.dx, 300));
  static final Path _right = _half(Rect.fromLTRB(_pivot.dx, -10, 480, 300));

  static Path _half(Rect side) =>
      Path.combine(PathOperation.intersect, _mark, Path()..addRect(side));

  static final Path _keyhole = Path()
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 15))
    ..addPolygon(const [
      Offset(-7, 6),
      Offset(7, 6),
      Offset(11, 34),
      Offset(-11, 34),
    ], true);

  /// The key pointing up, with the keyhole at its origin once it is in.
  static final Path _key = Path.combine(
    PathOperation.difference,
    Path()
      ..addRRect(_soft(const Rect.fromLTRB(-8, -62, 8, 130)))
      ..addRRect(_soft(const Rect.fromLTRB(0, -56, 30, -40)))
      ..addRRect(_soft(const Rect.fromLTRB(0, -30, 24, -14)))
      ..addRRect(_soft(const Rect.fromLTRB(-17, 92, 17, 106)))
      ..addOval(Rect.fromCircle(center: const Offset(0, 168), radius: 48)),
    Path()..addOval(Rect.fromCircle(center: const Offset(0, 176), radius: 20)),
  );

  /// The key once it is in: its teeth are inside the door.
  static final Path _keyIn = Path.combine(
    PathOperation.intersect,
    _key,
    Path()..addRect(const Rect.fromLTRB(-60, 0, 60, 230)),
  );

  static RRect _soft(Rect rect) =>
      RRect.fromRectAndRadius(rect, const Radius.circular(4));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    if (swing <= 0) {
      // Shut: one solid ground, so no hairline of the app shows down the middle.
      canvas.drawRect(Offset.zero & size, Paint()..color = flame);
      _paintLock(canvas, size);
    } else {
      _paintHalf(canvas, size, hinge: 0, angle: -swing);
      _paintHalf(canvas, size, hinge: size.width, angle: swing);
    }
    canvas.restore();
  }

  /// One half of the screen, swinging away from us on its outer edge.
  void _paintHalf(
    Canvas canvas,
    Size size, {
    required double hinge,
    required double angle,
  }) {
    final middle = size.width / 2;
    final half = Rect.fromLTRB(
      math.min(hinge, middle),
      0,
      math.max(hinge, middle),
      size.height,
    );
    final door = Matrix4.translationValues(hinge, size.height / 2, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, _perspective / middle))
      ..rotateY(angle)
      ..translateByDouble(-hinge, -size.height / 2, 0, 1);
    // Projected first: a clip set under perspective leaks at steep angles.
    final panel = Path()
      ..addPolygon([
        for (final corner in [
          half.topLeft,
          half.topRight,
          half.bottomRight,
          half.bottomLeft,
        ])
          MatrixUtils.transformPoint(door, corner),
      ], true);

    canvas
      ..save()
      ..clipPath(panel)
      ..drawPath(panel, Paint()..color = flame)
      ..save()
      ..transform(door.storage);
    _paintLock(canvas, size);
    canvas
      ..restore()
      ..drawPath(
        panel,
        Paint()
          ..color = ManoColors.scrim.withValues(
            alpha: _shading * math.sin(swing),
          ),
      )
      ..restore();
  }

  void _paintLock(Canvas canvas, Size size) {
    canvas.save();
    view.apply(canvas);
    final white = Paint()..color = Colors.white;

    if (parted <= 0) {
      canvas.drawPath(_mark, white);
    } else {
      final apart = Offset(_spring * parted, 0);
      canvas
        ..drawPath(_left.shift(-apart), white)
        ..drawPath(_right.shift(apart), white);
    }

    canvas
      ..translate(_pivot.dx, _pivot.dy)
      // The bow goes from six o'clock to three.
      ..rotate(-math.pi / 2 * turned);
    if (keyhole > 0) {
      canvas
        ..save()
        ..scale(keyhole)
        ..drawPath(_keyhole, Paint()..color = flame)
        ..restore();
    }
    if (slid > 0) _paintKey(canvas, size);
    canvas.restore();
  }

  void _paintKey(Canvas canvas, Size size) {
    final below = view.visible(size).bottom - _pivot.dy;
    final reach = size.longestSide / view.scale;
    // The ink that is the same in both modes; the palette's turns pale in dark.
    final ink = Paint()..color = ManoPalette.light.ink;
    if (slid >= 1) {
      canvas.drawPath(_keyIn, ink);
      return;
    }
    canvas
      ..save()
      // What is past the keyhole is inside the door.
      ..clipRect(Rect.fromLTRB(-reach, 0, reach, reach * 2))
      ..translate(0, (1 - slid) * (below + 62))
      ..drawPath(_key, ink)
      ..restore();
  }

  @override
  bool shouldRepaint(LockPainter old) =>
      old.view != view ||
      old.flame != flame ||
      old.keyhole != keyhole ||
      old.slid != slid ||
      old.turned != turned ||
      old.parted != parted ||
      old.swing != swing;
}
