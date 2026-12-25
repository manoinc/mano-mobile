import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';
import '../punto_m/outline.dart';

/// Between the middles of two neighbours, in wordmark units.
const double _pitch = 262;

/// Enough rings around the middle to pack a tall phone.
const int _rings = 7;

/// How far a bubble falls: clear of the tallest screen.
const double _fall = 4200;

final Path _whole = manoWordmarkM();
final Outline _circle = circleOutline(kMarkCentre, _pitch * .56);
final Outline _arch = alignedTo(_circle, MarkOutlines.arch);
final Outline _door = alignedTo(_circle, MarkOutlines.door);

typedef _Bubble = ({
  Offset centre,
  double radius,
  int tone,
  double far,
  double up,
  double luck,
});

/// A honeycomb around the middle, a little uneven so it reads as packed by hand.
final List<_Bubble> _bubbles = () {
  final random = math.Random(30);
  return [
    for (var row = -_rings; row <= _rings; row++)
      for (var column = -3; column <= 3; column++)
        if (row != 0 || column != 0)
          () {
            final away = Offset(
              (column + (row.isOdd ? .5 : 0)) * _pitch,
              row * _pitch * .866,
            );
            return (
              centre: kMarkCentre + away,
              radius: _pitch * (.38 + .1 * random.nextDouble()),
              // Dark next to the middle, so the white one stands out.
              tone: away.distance < _pitch * 1.1
                  ? column.isOdd
                        ? 1
                        : 2
                  : (column + 2 * row + random.nextInt(2)) % 4,
              far: away.distance / (_rings * _pitch),
              up: (_rings - row) / (2 * _rings),
              luck: random.nextDouble(),
            );
          }(),
  ];
}();

/// The field popping up around the middle, then falling from around the `m`.
void paintBubbles(
  Canvas canvas,
  OpeningClock clock, {
  required List<Color> tones,
}) {
  for (final bubble in _bubbles) {
    final born = 60 + (bubble.far * 240).round();
    final size = ManoMotion.entrance.transform(
      clock.arriving(born, born + 220),
    );
    // From the bottom up, as if the floor had gone.
    final leave = 480 + (bubble.up * 150 + bubble.luck * 50).round();
    final fallen = clock.arriving(leave, leave + 310);
    if (size == 0 || fallen == 1) continue;
    canvas.drawCircle(
      bubble.centre + Offset(0, ManoMotion.exit.transform(fallen) * _fall),
      bubble.radius * size,
      Paint()..color = tones[bubble.tone],
    );
  }
  canvas.drawPath(
    _middle(
      ManoMotion.entrance.transform(clock.arriving(40, 240)) -
          ManoMotion.travel.transform(clock.arriving(620, 900)),
    ),
    Paint()..color = Colors.white,
  );
}

/// The `m` at [round] 0, one more bubble at 1.
Path _middle(double round) => round <= 0
    ? _whole
    : (Path()
        ..addPolygon(lerpOutline(_arch, _circle, round), true)
        ..addPolygon(lerpOutline(_door, _circle, round), true));

/// Cuts the last bubble out of the splash: it grows from the `m`'s door.
class BubbleHole extends CustomClipper<Path> {
  const BubbleHole(this.grown);

  /// 0 is no hole, 1 is nothing left.
  final double grown;

  @override
  Path getClip(Size size) {
    final screen = Offset.zero & size;
    if (grown <= 0 || size.isEmpty) return Path()..addRect(screen);
    final door = DoorCamera(
      screen: size,
      letters: 0,
      open: 0,
    ).project(DoorCamera.doorOpening).center;
    final reach = (door - Offset.zero).distance + 1;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(screen)
      ..addOval(Rect.fromCircle(center: door, radius: reach * grown));
  }

  @override
  bool shouldReclip(BubbleHole old) => old.grown != grown;
}
