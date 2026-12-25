import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';

/// Streets drawn across the flame, a pin that lands on the `m`, and its ripple.
class MapPainter extends CustomPainter {
  MapPainter({required this.flame, required this.clock, required this.ripple});

  final Color flame;
  final OpeningClock clock;

  /// How far the ripple has opened onto the app, 0 to 1.
  final double ripple;

  /// The pin: its head's radius, and how far below its centre the tip is.
  static const double _head = 56;
  static const double _tip = 96;

  /// The `m`'s size inside the pin.
  static const double _carried = 0.62;

  /// When the pin falls and lands.
  static const int _falls = 400;
  static const int _lands = 620;

  /// How far the pin squashes when it lands.
  static const double _squash = 0.14;

  /// How far the grid leans, like a neighbourhood on a hillside.
  static const double _lean = -0.32;

  /// Each street's distance from the corner, along and across the hill.
  static const List<double> _calles = [
    0, 84, -96, 190, -186, 268, -290, 372, -384, 480, -470, 590, //
  ];
  static const List<double> _carreras = [0, 118, -104, 232, -226, 330, -338];

  static const double _street = 2;
  static const double _avenue = 6;

  /// How white streets and avenues are; opaque, so crossings stay even.
  static const double _streetTint = 0.26;
  static const double _avenueTint = 0.4;

  static final Path _m = manoWordmarkM();

  /// The street corner the pin lands on.
  static Offset cornerOn(Size screen) => screen.center(const Offset(0, _tip));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final corner = cornerOn(size);
    final reach = Offset(size.width / 2, corner.dy).distance;
    final hole = ripple * reach * 1.02;

    canvas.save();
    if (hole > 0) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(Rect.fromCircle(center: corner, radius: hole)),
      );
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = flame);
    _streets(canvas, corner, reach);
    _rings(canvas, corner, hole);
    _pin(canvas, size, corner);
    canvas.restore();
  }

  void _streets(Canvas canvas, Offset corner, double reach) {
    final street = Paint()
      ..color = Color.lerp(flame, Colors.white, _streetTint)!
      ..strokeWidth = _street
      ..strokeCap = StrokeCap.round;
    final avenue = Paint()
      ..color = Color.lerp(flame, Colors.white, _avenueTint)!
      ..strokeWidth = _avenue
      ..strokeCap = StrokeCap.round;

    canvas
      ..save()
      ..translate(corner.dx, corner.dy)
      ..rotate(_lean);
    // Backwards, so the two avenues that meet at the corner lie on top.
    for (final (i, y) in _calles.indexed.toList().reversed) {
      _line(
        canvas,
        Offset(-reach, y),
        Offset(reach, y),
        i,
        i == 0 ? avenue : street,
      );
    }
    for (final (i, x) in _carreras.indexed.toList().reversed) {
      _line(
        canvas,
        Offset(x, reach),
        Offset(x, -reach),
        i,
        i == 0 ? avenue : street,
      );
    }
    canvas.restore();
  }

  /// A street from [from] to [to]; every other one is drawn the other way.
  void _line(Canvas canvas, Offset from, Offset to, int index, Paint paint) {
    final start = index * 26;
    final t = ManoMotion.entrance.transform(clock.arriving(start, start + 420));
    if (t <= 0) return;
    final (a, b) = index.isEven ? (from, to) : (to, from);
    canvas.drawLine(a, Offset.lerp(a, b, t)!, paint);
  }

  /// One ring when the pin lands, and two running ahead of the opening.
  void _rings(Canvas canvas, Offset corner, double hole) {
    final landed = clock.arriving(_lands, 880);
    if (landed > 0 && landed < 1) {
      _ring(
        canvas,
        corner,
        ManoMotion.entrance.transform(landed) * _head * 1.6,
        1 - landed,
      );
    }
    if (hole > 0) {
      _ring(canvas, corner, hole * 1.14 + 6, 0.8);
      _ring(canvas, corner, hole * 1.34 + 14, 0.4);
    }
  }

  static void _ring(Canvas canvas, Offset at, double radius, double alpha) =>
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white.withValues(alpha: alpha),
      );

  void _pin(Canvas canvas, Size size, Offset corner) {
    final fallen = ManoMotion.exit.transform(clock.arriving(_falls, _lands));
    final landing = clock.arriving(_lands, 800);
    final squash = _squash * math.sin(landing * math.pi) * (1 - landing);
    final centre = size.center(Offset.zero);

    if (fallen > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: corner,
          width: _head * fallen,
          height: _head * 0.3 * fallen,
        ),
        Paint()..color = ManoColors.scrim.withValues(alpha: 0.22 * fallen),
      );
    }

    // Both the pin and the m it carries give at the knees, from the tip up.
    canvas
      ..save()
      ..translate(corner.dx, corner.dy)
      ..scale(1 + squash, 1 - squash)
      ..translate(-corner.dx, -corner.dy);

    final carried = lerpDouble(1, _carried, fallen)!;
    final scale = DoorCamera(screen: size, letters: 0, open: 0).scale * carried;
    final middle = Offset(
      kManoWordmarkGlyphExtents.first.$2 / 2,
      kManoWordmarkSize.height / 2,
    );
    final m = _m.transform(
      (Matrix4.translationValues(centre.dx, centre.dy, 0)
            ..scaleByDouble(scale, scale, 1, 1)
            ..translateByDouble(-middle.dx, -middle.dy, 0, 1))
          .storage,
    );
    final white = Paint()..color = Colors.white;
    canvas.drawPath(m, white);
    if (fallen > 0) {
      final pin = _pinShape(
        centre.translate(0, -(1 - fallen) * (corner.dy + _tip)),
      );
      canvas
        ..drawPath(pin, white)
        // Where the pin covers the m, the m turns flame.
        ..clipPath(pin)
        ..drawPath(m, Paint()..color = flame);
    }
    canvas.restore();
  }

  /// A map pin whose head is centred on [at].
  static Path _pinShape(Offset at) {
    final open = math.acos(_head / _tip);
    final shoulder = Offset(math.sin(open), math.cos(open)) * _head;
    const tip = Offset(0, _tip);
    // Just short of the tip on either side, to round it off.
    final near = Offset.lerp(tip, shoulder, 0.08)!;

    return (Path()
          ..moveTo(near.dx, near.dy)
          ..lineTo(shoulder.dx, shoulder.dy)
          ..arcTo(
            Rect.fromCircle(center: Offset.zero, radius: _head),
            math.pi / 2 - open,
            -2 * (math.pi - open),
            false,
          )
          ..lineTo(-near.dx, near.dy)
          ..quadraticBezierTo(tip.dx, tip.dy, near.dx, near.dy)
          ..close())
        .shift(at);
  }

  @override
  bool shouldRepaint(MapPainter old) =>
      old.flame != flame ||
      old.clock.arrived != clock.arrived ||
      old.clock.opened != clock.opened ||
      old.ripple != ripple;
}
