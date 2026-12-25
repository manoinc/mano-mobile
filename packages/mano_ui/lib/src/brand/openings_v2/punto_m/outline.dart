import 'dart:math' as math;
import 'dart:ui';

import '../../mano_logo_paths.g.dart';

/// Points along one closed outline; two of the same length can morph.
typedef Outline = List<Offset>;

/// How many points every outline has, enough for the `m`'s corners.
const int kOutlinePoints = 200;

/// The middle of the `m`, in wordmark units: the centre of the native still.
final Offset kMarkCentre = Offset(
  kManoWordmarkGlyphExtents.first.$2 / 2,
  kManoWordmarkSize.height / 2,
);

/// The two pieces of the `m`: the arch with its legs, and the door.
abstract final class MarkOutlines {
  static final Outline arch = resample(manoWordmarkM());
  static final Outline door = resample(manoWordmarkDoor());
}

/// [path]'s longest contour as evenly spaced points, always clockwise.
Outline resample(Path path) {
  final contour = path.computeMetrics().reduce(
    (a, b) => a.length >= b.length ? a : b,
  );
  final points = [
    for (var i = 0; i < kOutlinePoints; i++)
      contour
          .getTangentForOffset(contour.length * i / kOutlinePoints)!
          .position,
  ];
  return _area(points) < 0 ? points.reversed.toList() : points;
}

/// A circle starting at three o'clock, clockwise like the rest.
Outline circleOutline(Offset centre, double radius) => [
  for (var i = 0; i < kOutlinePoints; i++)
    centre + Offset.fromDirection(2 * math.pi * i / kOutlinePoints, radius),
];

/// [outline] renumbered so its points travel least from [from].
Outline alignedTo(Outline from, Outline outline) {
  var best = 0;
  var least = double.infinity;
  for (var shift = 0; shift < kOutlinePoints; shift++) {
    var travel = 0.0;
    for (var i = 0; i < kOutlinePoints; i++) {
      travel +=
          (outline[(i + shift) % kOutlinePoints] - from[i]).distanceSquared;
    }
    if (travel < least) {
      least = travel;
      best = shift;
    }
  }
  return [
    for (var i = 0; i < kOutlinePoints; i++)
      outline[(i + best) % kOutlinePoints],
  ];
}

/// The outline [t] of the way from [a] to [b].
Outline lerpOutline(Outline a, Outline b, double t) => [
  for (var i = 0; i < kOutlinePoints; i++) a[i] + (b[i] - a[i]) * t,
];

/// The closed shape inside [outline].
Path outlinePath(Outline outline) => Path()..addPolygon(outline, true);

/// Shoelace; positive is clockwise on a screen, where y points down.
double _area(Outline points) {
  var area = 0.0;
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    area += a.dx * b.dy - b.dx * a.dy;
  }
  return area;
}
