import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';

/// An `m` made of rubber, on a floor that holds two landings but not a third.
class RebotePainter extends CustomPainter {
  RebotePainter({required this.flame, required this.clock});

  final Color flame;
  final OpeningClock clock;

  /// How high the hops after the first landing go, in logical pixels.
  static const double _secondHop = 84;
  static const double _thirdHop = 30;

  static final Path _m = manoWordmarkM();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final mark = DoorCamera(
      screen: size,
      letters: 0,
      open: 0,
    ).project(_m.getBounds());
    final floor = mark.bottom;

    final given = ManoMotion.exit.transform(clock.opening(150, 430));
    final raised = ManoMotion.travel.transform(clock.opening(340, 680));
    // It hangs for a moment, until the gap is wide enough to fall through.
    final fallen = ManoMotion.exit.transform(clock.opening(330, 520));

    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    final ground = given <= 0 && raised <= 0
        ? (Path()..addRect(Offset.zero & size))
        : _broken(size, floor, given: given, raised: raised);
    canvas.drawPath(ground, Paint()..color = flame);

    final (:height, :squash) = _pose(floor);
    if (clock.arrived > 0 && given <= 0) _shadow(canvas, mark, height);

    void draw(Color color) => _mark(
      canvas,
      mark,
      dy: fallen * (size.height - mark.top) - height,
      squash: squash,
      color: color,
    );
    if (fallen > 0) {
      // Flame where the app is already showing, white where the flame still is.
      draw(flame);
      canvas.clipPath(ground);
    }
    draw(Colors.white);
    canvas.restore();
  }

  /// The wall sliding up, and the floor as two flaps hinged on the screen's sides.
  static Path _broken(
    Size size,
    double floor, {
    required double given,
    required double raised,
  }) {
    final half = size.width / 2;
    final flap = Path()
      ..addRect(Rect.fromLTWH(0, 0, half, size.height - floor));
    Path hung(double x, double side) => flap.transform(
      (Matrix4.translationValues(x, floor, 0)
            ..scaleByDouble(side, 1, 1, 1)
            ..rotateZ(given * math.pi / 2))
          .storage,
    );

    return Path()
      ..addRect(Rect.fromLTRB(0, 0, size.width, floor * (1 - raised)))
      ..addPath(hung(0, 1), Offset.zero)
      ..addPath(hung(size.width, -1), Offset.zero);
  }

  /// How high the `m` is, and how squashed: above 0 is flat, below 0 is tall.
  ({double height, double squash}) _pose(double floor) {
    if (clock.opened > 0) {
      final hop = clock.opening(0, 130);
      return (
        height: _thirdHop * _arc(hop),
        squash: -0.06 * _arc(hop) + 0.3 * _impact(clock.opening(130, 260)),
      );
    }

    // From above the screen, so the whole m has to clear the top edge.
    final launch = clock.arriving(90, 270);
    final drop = clock.arriving(280, 460);
    final hop = clock.arriving(520, 700);
    final flying = launch > 0 && drop < 1;
    return (
      height: flying
          ? (floor + 24) *
                (drop > 0
                    ? 1 - drop * drop
                    : ManoMotion.travel.transform(launch))
          : _secondHop * _arc(hop),
      squash: flying
          ? -0.22 * (drop > 0 ? drop : 1 - launch)
          : 0.26 * _impact(clock.arriving(0, 180)) * (launch > 0 ? 0 : 1) +
                0.42 * _impact(clock.arriving(460, 540)) -
                0.1 * _arc(hop) +
                0.34 * _impact(clock.arriving(700, 840)),
    );
  }

  /// Up and down again under gravity: 0, 1, 0.
  static double _arc(double t) => 4 * t * (1 - t);

  /// Flattened almost at once, then sprung back: 0, 1, 0.
  static double _impact(double t) {
    const hit = 0.3;
    return t < hit
        ? ManoMotion.entrance.transform(t / hit)
        : 1 - Curves.easeInOut.transform((t - hit) / (1 - hit));
  }

  /// What shows there is a floor: tight and dark under the m, gone when it is high.
  void _shadow(Canvas canvas, Rect mark, double height) {
    final near = 1 - (height / 160).clamp(0.0, 1.0);
    final seen = clock.arriving(0, 90) * near;
    if (seen <= 0) return;
    canvas.drawOval(
      Rect.fromCenter(
        center: mark.bottomCenter.translate(0, 5),
        width: mark.width * (1.35 - 0.35 * near),
        height: 8,
      ),
      Paint()..color = ManoColors.scrim.withValues(alpha: 0.22 * seen),
    );
  }

  /// The m standing on its feet, as wide as it is flat so it keeps its weight.
  static void _mark(
    Canvas canvas,
    Rect mark, {
    required double dy,
    required double squash,
    required Color color,
  }) {
    final scale = mark.width / _m.getBounds().width;
    canvas
      ..save()
      ..translate(mark.center.dx, mark.bottom + dy)
      ..scale(scale / (1 - squash), scale * (1 - squash))
      ..translate(-_m.getBounds().center.dx, -_m.getBounds().bottom)
      ..drawPath(_m, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(RebotePainter old) =>
      old.flame != flame ||
      old.clock.arrived != clock.arrived ||
      old.clock.opened != clock.opened;
}
