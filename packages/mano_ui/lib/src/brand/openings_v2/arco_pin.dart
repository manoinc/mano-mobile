import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_palette.dart';
import '../openings/arco/opening_stage.dart';
import 'arcos_apilados/mark_descriptor.dart';
import 'arcos_apilados/outline.dart';
import 'arcos_apilados/through_door.dart';

/// Splash direction "Del arco al pin" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningArcoPin extends StatelessWidget {
  const ManoOpeningArcoPin({
    required this.child,
    this.animate = true,
    this.ready = true,
    this.descriptor,
    this.onFirstFrame,
    super.key,
  });

  final Widget child;
  final bool animate;
  final bool ready;
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  /// Up fast, then down faster: 0 on the ground, 1 at the top.
  static double _height(OpeningClock clock) =>
      ManoMotion.entrance.transform(clock.arriving(60, 420)) *
      (1 - ManoMotion.exit.transform(clock.arriving(420, 600)));

  /// Flattens on landing and springs back: 0, 1, 0.
  static double _squash(double t) => math.sin(math.pi * t) * (1 - t);

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 760),
    open: const Duration(milliseconds: 540),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _PinPainter(
            palette: context.palette,
            gather: ManoMotion.travel.transform(clock.arriving(40, 240)),
            pinch: ManoMotion.travel.transform(clock.arriving(200, 420)),
            height: _height(clock),
            squash: _squash(clock.arriving(600, 760)),
            touch: clock.arriving(600, 760),
            ripple: ManoMotion.travel.transform(clock.opening(40, 460)),
            lead: ManoMotion.travel.transform(clock.opening(0, 400)),
            leave: ManoMotion.exit.transform(clock.opening(320, 540)),
          ),
        ),
        MarkDescriptor(
          descriptor,
          arrival: clock.arriving(600, 760),
          leaving: clock.opening(0, 100),
          below: _PinPainter.tipOn,
        ),
      ],
    ),
    child: child,
  );
}

/// The `m` gathers into an arch, the arch into a pin, and the pin lands.
class _PinPainter extends CustomPainter {
  _PinPainter({
    required this.palette,
    required this.gather,
    required this.pinch,
    required this.height,
    required this.squash,
    required this.touch,
    required this.ripple,
    required this.lead,
    required this.leave,
  });

  final ManoPalette palette;

  /// `m` to arch, then arch to pin, 0 to 1 each.
  final double gather;
  final double pinch;

  /// How high it is off the ground, 0 to 1.
  final double height;

  /// How flat the landing has pressed it, 0 to 1.
  final double squash;

  /// The small ring the landing itself leaves, 0 to 1.
  final double touch;

  /// The app's circle, and the ring running ahead of it, 0 to 1.
  final double ripple;
  final double lead;

  /// How far the pin has shrunk into its own tip, 0 to 1.
  final double leave;

  /// The tip, below the centre of the screen.
  static const double _tipBelow = 60;
  static const double _hop = 90;
  static const double _touchRadius = 72;

  /// A circle on the floor, seen from above and in front.
  static const double _floorTilt = 0.4;

  static double tipOn(Size screen) => screen.height / 2 + _tipBelow;

  // Drawn around the tip.
  static const double _radius = 44;
  static const Offset _head = Offset(0, -104);
  static final Outline _arch = solidArch(
    const Rect.fromLTRB(-_radius, -148, _radius, 0),
  );
  static final Outline _pin = Outline.trace(
    Path()
      ..moveTo(0, 0)
      ..cubicTo(-10, -26, -_radius, -58, -_radius, _head.dy)
      ..arcToPoint(
        const Offset(_radius, -104),
        radius: const Radius.circular(_radius),
      )
      ..cubicTo(_radius, -58, 10, -26, 0, 0)
      ..close(),
    const [
      Offset.zero,
      Offset.zero,
      Offset(_radius, -104),
      Offset(-_radius, -104),
    ],
  );
  static final Outline _doorway = solidArch(
    const Rect.fromLTRB(-20, -76, 20, 0),
  );
  static final Outline _eye = solidArch(
    const Rect.fromLTRB(-15, -124, 15, -86),
  );
  static final Outline _doorGone = Outline.point(Offset.zero, corners: 4);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = Offset.zero & size;
    final tip = Offset(size.width / 2, tipOn(size));
    final reach = tip.distance * 1.02;

    Path floorRing(double t) => Path()
      ..addOval(
        Rect.fromCenter(
          center: tip,
          width: 2 * reach * t,
          height: 2 * reach * t * (_floorTilt + (1 - _floorTilt) * t),
        ),
      );
    Path outside(Path hole) => Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(screen)
      ..addPath(hole, Offset.zero);

    final opened = floorRing(ripple);
    if (lead <= 0) {
      canvas.drawRect(screen, Paint()..color = palette.flame);
    } else {
      canvas
        ..drawPath(outside(floorRing(lead)), Paint()..color = palette.flame)
        ..save()
        ..clipPath(outside(opened))
        ..drawPath(floorRing(lead), Paint()..color = palette.clay)
        ..restore();
    }

    if (touch > 0 && touch < 1) {
      final spread = ManoMotion.entrance.transform(touch);
      canvas.drawOval(
        Rect.fromCenter(
          center: tip,
          width: 2 * _touchRadius * spread,
          height: 2 * _touchRadius * spread * _floorTilt,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - touch)
          ..color = Colors.white,
      );
    }

    if (leave >= 1) return;
    final (body, door) = _shapes(size, tip);

    // White on flame, flame on the app: it turns where the ripple has passed.
    if (ripple <= 0) {
      canvas
        ..drawPath(body, Paint()..color = Colors.white)
        ..drawPath(door, Paint()..color = Colors.white);
    } else {
      canvas
        ..save()
        ..clipPath(outside(opened))
        ..drawPath(body, Paint()..color = Colors.white)
        ..restore()
        ..save()
        ..clipPath(opened)
        ..drawPath(body, Paint()..color = palette.flame)
        ..restore();
    }
  }

  /// The body with its hole, and what is left of the `m`'s door inside it.
  (Path, Path) _shapes(Size size, Offset tip) {
    final rest = restingMark(size);
    final lift = Offset(0, -height * _hop);

    Path shape(Outline mark, Outline arch, Outline pin) {
      final local = Outline.lerp(arch, pin, pinch).map(
        (point) =>
            tip +
            lift +
            Offset(
              point.dx * (1 + 0.35 * squash) * (1 - leave),
              point.dy * (1 - 0.3 * squash) * (1 - leave),
            ),
      );
      return Outline.lerp(
        mark.place(rest.origin, rest.scale),
        local,
        gather,
      ).path;
    }

    return (
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(shape(MarkOutlines.silhouette, _arch, _pin), Offset.zero)
        ..addPath(shape(MarkOutlines.counter, _doorway, _eye), Offset.zero),
      shape(MarkOutlines.door, _doorGone, _doorGone),
    );
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.palette != palette ||
      old.gather != gather ||
      old.pinch != pinch ||
      old.height != height ||
      old.squash != squash ||
      old.touch != touch ||
      old.ripple != ripple ||
      old.lead != lead ||
      old.leave != leave;
}
