import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';

/// A hammer that knocks the two halves of the `m` home, then its door open.
class MartilloPainter extends CustomPainter {
  MartilloPainter({
    required this.flame,
    required this.head,
    required this.handle,
    required this.zoom,
    required this.clock,
  });

  final Color flame;
  final Color head;
  final Color handle;

  /// How much bigger than its launch size the `m` is.
  final double zoom;
  final OpeningClock clock;

  // The beats, in milliseconds; the third tap is on the opening's clock.
  static const int _firstHit = 340;
  static const int _secondHit = 560;
  static const int _thirdHit = 90;
  static const int _strike = 80;

  /// What each tap lands on: a hump, the other, then the dip above the door.
  static const List<Offset> _targets = [
    Offset(105, 0),
    Offset(358, 0),
    Offset(231, 41),
  ];

  /// How far a loose half stands off, in wordmark units and radians.
  static const double _lift = 58;
  static const double _tilt = 0.13;

  /// How far back the hammer is swung.
  static const double _raised = 0.85;

  static final Path _door = manoWordmarkDoor();
  static final Path _arch = Path.combine(
    PathOperation.difference,
    manoWordmarkM(),
    _door,
  );
  static final Path _left = Path.combine(
    PathOperation.intersect,
    _arch,
    Path()..addRect(const Rect.fromLTRB(-10, -10, 231, 300)),
  );
  static final Path _right = Path.combine(
    PathOperation.intersect,
    _arch,
    Path()..addRect(const Rect.fromLTRB(231, -10, 480, 300)),
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final camera = DoorCamera(
      screen: size,
      letters: 0,
      open: clock.opening(180, 640),
    );
    final resting = DoorCamera(screen: size, letters: 0, open: 0);

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(zoom)
      ..translate(-size.width / 2, -size.height / 2)
      ..save();
    _stand(canvas, camera);
    _ground(canvas, size, camera);
    _mark(canvas, size, camera);
    canvas.restore();

    _stand(canvas, resting);
    _sparks(canvas);
    _hammer(canvas, size, resting);
    canvas.restore();
  }

  static void _stand(Canvas canvas, DoorCamera camera) => canvas
    ..translate(camera.origin.dx, camera.origin.dy)
    ..scale(camera.scale);

  static Rect _screen(Size size, DoorCamera camera) => Rect.fromLTWH(
    -camera.origin.dx / camera.scale,
    -camera.origin.dy / camera.scale,
    size.width / camera.scale,
    size.height / camera.scale,
  );

  void _ground(Canvas canvas, Size size, DoorCamera camera) {
    final screen = _screen(size, camera);
    if (clock.opened < _thirdHit) {
      // Shut: solid, so no hairline of the app shows around the door.
      canvas.drawRect(screen, Paint()..color = flame);
      return;
    }
    // Dark behind the door at first; without it a white app hides the drop.
    final shade = 1 - clock.opening(_thirdHit + 60, 360);
    canvas
      ..drawPath(
        _door,
        Paint()..color = ManoColors.scrim.withValues(alpha: shade),
      )
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(screen)
          ..addPath(_door, Offset.zero),
        Paint()..color = flame,
      );
  }

  void _mark(Canvas canvas, Size size, DoorCamera camera) {
    final white = Paint()..color = Colors.white;
    final loosened =
        ManoMotion.entrance.transform(clock.arriving(20, 200)) *
        (1 - clock.opening(0, _thirdHit));
    final left = loosened * (1 - clock.arriving(_firstHit - 25, _firstHit));
    final right = loosened * (1 - clock.arriving(_secondHit - 25, _secondHit));

    if (left <= 0 && right <= 0) {
      canvas.drawPath(_arch, white);
    } else {
      _half(canvas, _left, const Offset(53, 280), left, -1, white);
      _half(canvas, _right, const Offset(410, 280), right, 1, white);
    }

    final drop = ManoMotion.exit.transform(clock.opening(_thirdHit, 380));
    final fall = _screen(size, camera).bottom - _door.getBounds().top;
    canvas.drawPath(_door.shift(Offset(0, drop * fall)), white);
  }

  /// One half of the arch, standing [loose] off its foot and leaning outwards.
  static void _half(
    Canvas canvas,
    Path half,
    Offset foot,
    double loose,
    double side,
    Paint paint,
  ) => canvas
    ..save()
    ..translate(foot.dx, foot.dy - _lift * loose)
    ..rotate(side * _tilt * loose)
    ..translate(-foot.dx, -foot.dy)
    ..drawPath(half, paint)
    ..restore();

  /// Three short strokes that fly off each tap.
  void _sparks(Canvas canvas) {
    final bursts = [
      clock.arriving(_firstHit, _firstHit + 170),
      clock.arriving(_secondHit, _secondHit + 170),
      clock.opening(_thirdHit, _thirdHit + 170),
    ];
    for (final (i, burst) in bursts.indexed) {
      if (burst <= 0 || burst >= 1) continue;
      final out = ManoMotion.entrance.transform(burst);
      final paint = Paint()
        ..color = Colors.white
        ..strokeWidth = 11 * (1 - burst)
        ..strokeCap = StrokeCap.round;
      for (final angle in const [-2.75, -2.35, -0.8, -0.4]) {
        final way = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(
          _targets[i] + way * (62 + 70 * out),
          _targets[i] + way * (84 + 95 * out),
          paint,
        );
      }
    }
  }

  /// Where the hammer's face lands, and how far back it is swung.
  ({Offset face, double swing}) get _pose {
    double struck(double strike, double recoil) =>
        1 - ManoMotion.exit.transform(strike) + _ease(recoil);

    final toSecond = _ease(
      clock.arriving(_firstHit + 20, _secondHit - _strike),
    );
    final toThird = _ease(clock.arriving(_secondHit + 20, 710));
    final first = struck(
      clock.arriving(_firstHit - _strike, _firstHit),
      clock.arriving(_firstHit + 20, _firstHit + 130),
    );
    final second = struck(
      clock.arriving(_secondHit - _strike, _secondHit),
      clock.arriving(_secondHit + 20, 710),
    );
    final third = struck(
      clock.opening(_thirdHit - _strike, _thirdHit),
      clock.opening(_thirdHit + 20, _thirdHit + 140),
    );
    final face = Offset.lerp(
      Offset.lerp(_targets[0], _targets[1], toSecond),
      _targets[2],
      toThird,
    )!;
    // Off its last target it is raised, so the smallest swing is the live one.
    return (
      face: face,
      swing: _raised * math.min(first, math.min(second, third)),
    );
  }

  static double _ease(double t) => Curves.easeInOutCubic.transform(t);

  void _hammer(Canvas canvas, Size size, DoorCamera resting) {
    final beside = _screen(size, resting).right + _reach;
    final arriving = 1 - ManoMotion.entrance.transform(clock.arriving(60, 260));
    final leaving = ManoMotion.exit.transform(clock.opening(150, 380));
    if (arriving >= 1 || leaving >= 1) return;

    final (:face, :swing) = _pose;
    final away = math.max(arriving, leaving);
    final grip = face + const Offset(_reach, -_face);
    canvas
      ..save()
      ..translate(grip.dx + away * (beside - grip.dx), grip.dy - away * 300)
      ..rotate(swing);

    // A flame edge keeps the tool legible over the white, in both modes.
    final edge = Paint()
      ..color = flame
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 20;
    canvas
      ..drawPath(_handlePath, edge)
      ..drawPath(_headPath, edge)
      ..drawPath(_handlePath, Paint()..color = handle)
      ..drawPath(_headPath, Paint()..color = head)
      ..restore();
  }

  /// From the hand to the middle of the head, and from there to its face.
  static const double _reach = 330;
  static const double _face = 98;

  static final Path _handlePath = Path()
    ..addRRect(
      RRect.fromLTRBR(-_reach, -22, 50, 22, const Radius.circular(22)),
    );

  /// The hand is the origin; the claw curls away from the face.
  static final Path _headPath = Path()
    ..moveTo(-_reach - 56, _face)
    ..lineTo(-_reach + 56, _face)
    ..lineTo(-_reach + 56, 56)
    ..lineTo(-_reach + 40, 40)
    ..lineTo(-_reach + 40, -36)
    ..cubicTo(-_reach + 40, -90, -_reach - 4, -124, -_reach - 70, -128)
    ..cubicTo(-_reach - 42, -98, -_reach - 40, -70, -_reach - 40, -36)
    ..lineTo(-_reach - 40, 40)
    ..lineTo(-_reach - 56, 56)
    ..close();

  @override
  bool shouldRepaint(MartilloPainter old) =>
      old.clock.arrived != clock.arrived ||
      old.clock.opened != clock.opened ||
      old.flame != flame ||
      old.zoom != zoom ||
      old.head != head ||
      old.handle != handle;
}
