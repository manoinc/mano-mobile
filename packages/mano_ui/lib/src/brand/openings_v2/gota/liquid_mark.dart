import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart' show Colors;

import '../../../theme/mano_motion.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';
import '../punto_m/goo.dart';
import '../punto_m/outline.dart';

/// When the flame has left the top of the screen, in milliseconds.
const double kGroundClear = 190;

/// The blob's radius at rest, and big enough to be the whole ground.
const double _blob = 145;
const double _flood = 4000;

/// Drops the flame leaves behind: where, how big, and when they are pulled in.
const List<({double angle, double away, double radius, int leaves})> _left = [
  (angle: -2.2, away: 400, radius: 46, leaves: 420),
  (angle: -.5, away: 440, radius: 34, leaves: 460),
  (angle: 1.9, away: 420, radius: 54, leaves: 490),
];

final Path _whole = manoWordmarkM();
final Outline _circle = circleOutline(kMarkCentre, _blob);
final Outline _arch = alignedTo(_circle, MarkOutlines.arch);
final Outline _door = alignedTo(_circle, MarkOutlines.door);
final Outline _drained = alignedTo(_arch, MarkOutlines.door);
final Outline _nothing = circleOutline(kMarkCentre, 0);

/// The phone's own still, for reduced motion.
void paintNativeMark(Canvas canvas) =>
    canvas.drawPath(_whole, Paint()..color = Colors.white);

/// The flame ground drawing in to a blob, the blob to the `m`, the `m` into its own door.
void paintLiquid(Canvas canvas, OpeningClock clock, {required Color flame}) {
  final ink = Paint()..color = flame;
  final settled = ManoMotion.travel.transform(clock.arriving(700, 940));
  final drain = ManoMotion.travel.transform(clock.opening(0, 200));

  if (settled >= 1) {
    if (drain <= 0) {
      canvas.drawPath(_whole, ink);
    } else {
      canvas
        ..drawPath(outlinePath(lerpOutline(_arch, _drained, drain)), ink)
        ..drawPath(outlinePath(_door), ink);
    }
    return;
  }

  final drops = _drops(clock);
  final body = _wobbled(gooOutline(drops, 0), clock);
  canvas.drawPath(outlinePath(lerpOutline(body, _arch, settled)), ink);
  if (settled > 0) {
    canvas.drawPath(outlinePath(lerpOutline(_circle, _door, settled)), ink);
  }
  for (var i = 1; i < drops.length; i++) {
    canvas.drawPath(outlinePath(gooOutline(drops, i)), ink);
  }

  // The native mark, swallowed by the flame closing over it.
  final gone = ManoMotion.travel.transform(clock.arriving(80, 340));
  if (gone < 1) {
    final white = Paint()..color = Colors.white;
    if (gone <= 0) {
      canvas.drawPath(_whole, white);
    } else {
      for (final piece in [_arch, _door]) {
        canvas.drawPath(outlinePath(lerpOutline(piece, _nothing, gone)), white);
      }
    }
  }
}

/// The body first, then whichever drops have not been swallowed yet.
List<Drop> _drops(OpeningClock clock) {
  final ebb = ManoMotion.travel.transform(clock.arriving(20, 420));
  // Geometric, so the edge is seen crossing the screen.
  final radius = _flood * math.pow(_blob / _flood, ebb);
  return [
    (centre: kMarkCentre, radius: radius),
    for (final drop in _left)
      if (clock.arriving(drop.leaves, drop.leaves + 230) case final home
          when ebb > 0 && home < 1)
        (
          centre:
              kMarkCentre +
              Offset.fromDirection(
                drop.angle,
                drop.away * (1 - ManoMotion.travel.transform(home)),
              ),
          radius: drop.radius * (1 - ManoMotion.exit.transform(home)),
        ),
  ];
}

/// Ripples round the edge, still while it is the ground and once it is the `m`.
Outline _wobbled(Outline outline, OpeningClock clock) {
  final time = clock.arrived / 1000;
  final height =
      .11 * clock.arriving(60, 300) * (1 - clock.arriving(500, 940) * .6);
  return [
    for (var i = 0; i < outline.length; i++)
      kMarkCentre +
          (outline[i] - kMarkCentre) *
              (1 +
                  height *
                      (.65 *
                              math.sin(
                                4 * math.pi * i / outline.length + time * 17,
                              ) +
                          .35 *
                              math.sin(
                                6 * math.pi * i / outline.length - time * 23,
                              ))),
  ];
}
