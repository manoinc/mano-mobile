import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_palette.dart';
import '../mano_logo_paths.g.dart';
import '../openings/arco/opening_stage.dart';
import 'arcos_apilados/mark_descriptor.dart';
import 'arcos_apilados/outline.dart';
import 'arcos_apilados/through_door.dart';

/// Splash direction "Arco elástico" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningArcoElastico extends StatelessWidget {
  const ManoOpeningArcoElastico({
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

  /// A damped spring from 0 to 1 that overshoots once and is still by the end.
  static double _spring(double t) => t <= 0 || t >= 1
      ? t
      : 1 - math.exp(-4 * t) * math.cos(2 * math.pi * t) * (1 - t);

  /// The bar's way up: 0 at the bottom edge, 1 past the top.
  static double _climb(OpeningClock clock) =>
      ManoMotion.travel.transform(clock.opening(200, 600));

  /// How far the bar bows, following how fast it is climbing.
  static double _bow(OpeningClock clock) =>
      math.sin(math.pi * _climb(clock)) * _bowBy;
  static const double _bowBy = 56;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 840),
    open: const Duration(milliseconds: 600),
    placeChild: (clock, child) => LayoutBuilder(
      builder: (context, constraints) => Transform.translate(
        offset: Offset(
          0,
          (1 - _climb(clock)) * constraints.maxHeight - _bow(clock),
        ),
        child: child,
      ),
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _BandPainter(
            palette: context.palette,
            crouch: math.sin(math.pi * clock.arriving(30, 170)),
            stretch:
                _spring(clock.arriving(120, 560)) *
                (1 - ManoMotion.travel.transform(clock.arriving(460, 680))),
            land:
                math.sin(2 * math.pi * clock.arriving(640, 840)) *
                (1 - clock.arriving(640, 840)),
            flatten: ManoMotion.travel.transform(clock.opening(0, 240)),
            climb: _climb(clock),
            bow: _bow(clock),
          ),
        ),
        MarkDescriptor(
          descriptor,
          arrival: clock.arriving(680, 840),
          leaving: clock.opening(0, 80),
        ),
      ],
    ),
    child: child,
  );
}

/// One elastic band: the `m`, a tall arch, the `m` again, then a flat bar.
class _BandPainter extends CustomPainter {
  _BandPainter({
    required this.palette,
    required this.crouch,
    required this.stretch,
    required this.land,
    required this.flatten,
    required this.climb,
    required this.bow,
  });

  final ManoPalette palette;

  /// Gathering itself before the jump, 0 to 1 and back.
  final double crouch;

  /// From the `m` to the tall arch, past 1 as it overshoots.
  final double stretch;

  /// The landing's squash, then its smaller rebound.
  final double land;

  /// From the `m` to a bar along the bottom edge, 0 to 1.
  final double flatten;

  /// The bar's way up the screen, 0 to 1.
  final double climb;

  /// How far the bar's middle runs ahead of its ends, in logical pixels.
  final double bow;

  /// How thick the bar is.
  static const double bar = 14;

  /// The tall arch: its height as a share of the screen's, and its proportions.
  static const double _tall = 0.36;
  static const double _halfWidth = 0.19;
  static const double _thickness = 0.095;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rest = restingMark(size);
    final floor = rest.project(Offset.zero & kManoWordmarkSize).bottom;
    final middle = size.width / 2;

    if (climb > 0) {
      _pull(canvas, size);
      return;
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.flame);

    // Feet planted: everything elastic happens above the floor.
    final squash = 0.24 * crouch + 0.2 * land;
    Offset elastic(Offset point) => Offset(
      middle + (point.dx - middle) * (1 + squash * 0.6),
      floor + (point.dy - floor) * (1 - squash),
    );

    final tall = hollowArch(
      Rect.fromLTRB(
        middle - size.width * _halfWidth,
        floor - size.height * _tall,
        middle + size.width * _halfWidth,
        floor,
      ),
      size.width * _thickness,
    );
    final band = Outline.lerp(
      MarkOutlines.arch.place(rest.origin, rest.scale),
      tall,
      stretch,
    ).map(elastic);
    // The door ducks into the floor while the arch is up.
    final door = MarkOutlines.door
        .place(rest.origin, rest.scale)
        .map(
          (point) => Offset(
            point.dx,
            floor + (point.dy - floor) * (1 - stretch).clamp(0.0, 1.0),
          ),
        )
        .map(elastic);

    final white = Paint()..color = Colors.white;
    final fallen = flatBar(
      Rect.fromLTRB(0, size.height - bar, size.width, size.height),
    );
    canvas
      ..drawPath(Outline.lerp(band, fallen, flatten).path, white)
      ..drawPath(
        door
            .map(
              (point) => Offset(
                point.dx,
                point.dy + (size.height - point.dy) * flatten,
              ),
            )
            .path,
        white,
      );
  }

  /// The bar on its way up: flame above it, the app below.
  void _pull(Canvas canvas, Size size) {
    final crown = (1 - climb) * size.height - bar - bow;
    final middle = size.width / 2;

    // A quadratic peaks halfway to its control point.
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, crown + bow)
          ..quadraticBezierTo(middle, crown - bow, 0, crown + bow)
          ..close(),
        Paint()..color = palette.flame,
      )
      ..drawPath(
        Path()
          ..moveTo(0, crown + bow)
          ..quadraticBezierTo(middle, crown - bow, size.width, crown + bow)
          ..relativeLineTo(0, bar)
          ..quadraticBezierTo(middle, crown - bow + bar, 0, crown + bow + bar)
          ..close(),
        Paint()
          ..color = Color.lerp(
            Colors.white,
            palette.clay,
            (climb * 3).clamp(0, 1),
          )!,
      );
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.palette != palette ||
      old.crouch != crouch ||
      old.stretch != stretch ||
      old.land != land ||
      old.flatten != flatten ||
      old.climb != climb ||
      old.bow != bow;
}
