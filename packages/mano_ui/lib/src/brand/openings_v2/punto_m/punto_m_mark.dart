import 'dart:ui';

import '../../mano_logo_paths.g.dart';
import 'goo.dart';
import 'outline.dart';

const double _dot = 44;
const double _grown = 86;

/// Where each half ends up: over its own leg.
const double _apart = 128;

/// Half a unit of overlap, so the two halves leave no seam.
const double _seam = 0.5;

final Path _whole = manoWordmarkM();

/// The arch cut down the middle: a hump and a leg each.
final List<Outline> _halves = [
  for (final side in [
    Rect.fromLTRB(-10, -10, kMarkCentre.dx + _seam, 300),
    Rect.fromLTRB(kMarkCentre.dx - _seam, -10, 480, 300),
  ])
    alignedTo(
      circleOutline(kMarkCentre, _dot),
      resample(
        Path.combine(
          PathOperation.intersect,
          outlinePath(MarkOutlines.arch),
          Path()..addRect(side),
        ),
      ),
    ),
];

final Outline _door = alignedTo(
  circleOutline(kMarkCentre, _dot),
  MarkOutlines.door,
);

/// The `m` gathering into one dot, the dot into two, and the two into the `m`.
Path puntoMMark({
  required double gather,
  required double grow,
  required double split,
  required double stretch,
  required double door,
}) {
  if (gather <= 0 || (stretch >= 1 && door >= 1)) return _whole;

  if (gather < 1) {
    final dot = _dots(0, 0).first;
    return _join([
      for (final piece in [..._halves, _door]) lerpOutline(piece, dot, gather),
    ]);
  }
  final dots = _dots(grow, split);
  return _join([
    for (var i = 0; i < 2; i++) lerpOutline(dots[i], _halves[i], stretch),
    if (door > 0) _rising(door),
  ]);
}

/// One dot at [split] 0, two that have just let go at 1.
List<Outline> _dots(double grow, double split) {
  // Two drops in one place pull as hard as one that is bigger by √2.
  final radius = (_dot + (_grown - _dot) * grow) * (0.72 + 0.28 * split);
  final drops = [
    for (final side in [-1, 1])
      (centre: kMarkCentre + Offset(side * split * _apart, 0), radius: radius),
  ];
  return [gooOutline(drops, 0), gooOutline(drops, 1)];
}

/// The door growing up from the floor between the legs.
Outline _rising(double door) {
  final floor = kManoWordmarkSize.height;
  return [
    for (final point in _door)
      Offset(point.dx, floor + (point.dy - floor) * door),
  ];
}

Path _join(List<Outline> outlines) {
  final path = Path();
  for (final outline in outlines) {
    path.addPolygon(outline, true);
  }
  return path;
}
