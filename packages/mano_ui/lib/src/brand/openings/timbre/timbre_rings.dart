import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../mano_doorway.dart';

/// The `m` on flame with a doorbell ringing in its door; the opening owns the clock.
class TimbreRings extends StatelessWidget {
  const TimbreRings({
    required this.ring,
    required this.reveal,
    required this.inward,
    this.descriptor,
    super.key,
  });

  /// How far the first ring has travelled, 0 to 1.
  final double ring;

  /// How far the second ring has opened onto the app, 0 to 1.
  final double reveal;

  /// Whether rings close on the door instead of leaving it.
  final bool inward;

  final String? descriptor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final screen = constraints.biggest;
      final door = DoorCamera(
        screen: screen,
        letters: 0,
        open: 0,
      ).project(DoorCamera.doorOpening).center;

      return CustomPaint(
        foregroundPainter: _RingsPainter(
          door: door,
          ring: ring,
          reveal: reveal,
          inward: inward,
        ),
        child: ClipPath(
          clipper: _FlameClipper(door: door, reveal: reveal, inward: inward),
          clipBehavior: reveal > 0 ? Clip.antiAlias : Clip.none,
          child: RepaintBoundary(
            child: ManoDoorway(
              letters: 0,
              open: 0,
              descriptor: descriptor,
              descriptorArrival: ManoMotion.entrance.transform(ring),
            ),
          ),
        ),
      );
    },
  );
}

/// What is left of the flame ground once the second ring has got to [reveal].
Path timbreFlame({
  required Size screen,
  required Offset door,
  required double reveal,
  required bool inward,
}) {
  final edge = Path()
    ..addOval(
      Rect.fromCircle(
        center: door,
        radius: _edgeRadius(screen, door, reveal, inward: inward),
      ),
    );
  if (inward) return edge;
  return edge
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & screen);
}

/// The second ring's radius: door to past the furthest corner, or back.
double _edgeRadius(
  Size screen,
  Offset door,
  double reveal, {
  required bool inward,
}) {
  final travelled = ManoMotion.travel.transform(reveal);
  return _reach(screen, door) * (inward ? 1 - travelled : travelled);
}

/// The distance from the door to past the furthest corner.
double _reach(Size screen, Offset door) =>
    Offset(
      door.dx > screen.width / 2 ? door.dx : screen.width - door.dx,
      door.dy > screen.height / 2 ? door.dy : screen.height - door.dy,
    ).distance +
    1;

class _FlameClipper extends CustomClipper<Path> {
  _FlameClipper({
    required this.door,
    required this.reveal,
    required this.inward,
  });

  final Offset door;
  final double reveal;
  final bool inward;

  @override
  Path getClip(Size size) =>
      timbreFlame(screen: size, door: door, reveal: reveal, inward: inward);

  @override
  bool shouldReclip(_FlameClipper old) =>
      old.door != door || old.reveal != reveal || old.inward != inward;
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({
    required this.door,
    required this.ring,
    required this.reveal,
    required this.inward,
  });

  final Offset door;
  final double ring;
  final double reveal;
  final bool inward;

  /// How far the first ring gets, as a share of the screen's short side.
  static const double _firstReach = 0.46;

  static const double _softness = 0.7;
  static const double _firstWidth = 10;
  static const double _edgeWidth = 12;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.clipRect(Offset.zero & size);

    if (ring > 0 && ring < 1) {
      final travelled = ManoMotion.entrance.transform(ring);
      final out = inward ? 1 - travelled : travelled;
      // Outward it thins as it dies; inward it gathers before landing.
      final strength = inward ? (ring * 4).clamp(0.0, 1.0) : 1 - ring;
      _ring(
        canvas,
        radius: size.shortestSide * _firstReach * out,
        width: _firstWidth * (1 - out * 0.6),
        alpha: strength * _softness,
      );
    }

    if (reveal > 0) {
      // The rim sits on the flame side, so it reads over a white app too.
      final edge = _edgeRadius(size, door, reveal, inward: inward);
      _ring(
        canvas,
        radius: inward ? edge - _edgeWidth / 2 : edge + _edgeWidth / 2,
        width: _edgeWidth,
        alpha: _softness,
      );
    }
  }

  void _ring(
    Canvas canvas, {
    required double radius,
    required double width,
    required double alpha,
  }) {
    if (radius <= 0) return;
    canvas.drawCircle(
      door,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = Colors.white.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.door != door ||
      old.ring != ring ||
      old.reveal != reveal ||
      old.inward != inward;
}
