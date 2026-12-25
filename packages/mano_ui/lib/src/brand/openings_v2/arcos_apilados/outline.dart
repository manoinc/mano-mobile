import 'dart:math' as math;
import 'dart:ui';

import '../../mano_logo_paths.g.dart';

/// A closed outline as a fixed number of points between named corners, so any
/// two with the same corners can be interpolated point by point.
class Outline {
  const Outline(this._points);

  /// Walks the longest contour of [path] from corner to corner; [corners] are
  /// the points nearest to it, in order, and may coincide.
  factory Outline.trace(Path path, List<Offset> corners) {
    final contour = path.computeMetrics().reduce(
      (a, b) => a.length >= b.length ? a : b,
    );
    final length = contour.length;
    Offset at(double offset) =>
        contour.getTangentForOffset(offset % length)!.position;

    final stops = [for (final corner in corners) _nearest(at, length, corner)];
    double gap(int i) => (stops[(i + 1) % stops.length] - stops[i]) % length;

    // Drawn the other way round, the gaps go around more than once.
    var around = 0.0;
    for (var i = 0; i < stops.length; i++) {
      around += gap(i);
    }
    final backwards = around > length * 1.5;

    return Outline([
      for (var i = 0; i < stops.length; i++)
        for (var step = 0; step < _perSpan; step++)
          at(
            stops[i] +
                (backwards && gap(i) > 0 ? gap(i) - length : gap(i)) *
                    step /
                    _perSpan,
          ),
    ]);
  }

  /// Made of [spans], each from its corner to the next; cheap enough per frame.
  Outline.spans(List<Offset Function(double t)> spans)
    : _points = [
        for (final span in spans)
          for (var step = 0; step < _perSpan; step++) span(step / _perSpan),
      ];

  /// Everything gathered into one point, for a shape with [corners] corners.
  Outline.point(Offset at, {required int corners})
    : _points = List.filled(corners * _perSpan, at);

  final List<Offset> _points;

  /// Enough that a crown as wide as the screen still looks round.
  static const int _perSpan = 48;

  static double _nearest(
    Offset Function(double) at,
    double length,
    Offset corner,
  ) {
    const steps = 160;
    double search(double from, double until) {
      var best = from;
      var distance = double.infinity;
      for (var i = 0; i <= steps; i++) {
        final offset = from + (until - from) * i / steps;
        final here = (at(offset) - corner).distanceSquared;
        if (here < distance) (best, distance) = (offset, here);
      }
      return best;
    }

    // Roughly, then closely around the first answer.
    final near = search(0, length);
    final step = length / steps;
    return search(near - step, near + step) % length;
  }

  /// Between [a] and [b]; [t] may overshoot either end.
  static Outline lerp(Outline a, Outline b, double t) => Outline([
    for (var i = 0; i < a._points.length; i++)
      a._points[i] + (b._points[i] - a._points[i]) * t,
  ]);

  /// Scaled from its own origin, then moved so that origin is at [origin].
  Outline place(Offset origin, double scale) =>
      map((point) => origin + point * scale);

  Outline map(Offset Function(Offset) move) =>
      Outline([for (final point in _points) move(point)]);

  Path get path => Path()..addPolygon(_points, true);
}

/// The wordmark's `m` as nested shapes, in wordmark coordinates.
abstract final class MarkOutlines {
  static final Path _body = Path.combine(
    PathOperation.difference,
    manoWordmarkM(),
    manoWordmarkDoor(),
  );

  /// The `m` without its door: an arch with a thickness.
  static final Outline arch = Outline.trace(_body, const [
    Offset(0, 280),
    Offset(106, 280),
    Offset(106, 128),
    Offset(357, 128),
    Offset(357, 280),
    Offset(462, 280),
    Offset(462, 95),
    Offset(0, 95),
  ]);

  /// The same `m` filled in between its legs.
  static final Outline silhouette = Outline.trace(
    Path.combine(
      PathOperation.union,
      _body,
      Path()..addRect(const Rect.fromLTRB(60, 100, 400, 280)),
    ),
    solidCorners(const Rect.fromLTRB(0, 0, 462.8, 280), 95),
  );

  /// What is between the legs, door included.
  static final Outline counter = Outline.trace(
    Path.combine(
      PathOperation.difference,
      Path()..addRect(const Rect.fromLTRB(60, 100, 400, 280)),
      _body,
    ),
    solidCorners(const Rect.fromLTRB(106, 128, 357, 280), 135),
  );

  static final Outline door = Outline.trace(
    manoWordmarkDoor(),
    solidCorners(const Rect.fromLTRB(179, 182, 283, 280), 194),
  );
}

/// Both feet, then both springings, of a solid shape filling [bounds].
List<Offset> solidCorners(Rect bounds, double springing) => [
  bounds.bottomLeft,
  bounds.bottomRight,
  Offset(bounds.right, springing),
  Offset(bounds.left, springing),
];

Offset Function(double) _line(Offset from, Offset to) =>
    (t) => from + (to - from) * t;

/// Over the top of a circle, from one side to the other.
Offset Function(double) _over(
  Offset centre,
  double radius, {
  required bool leftward,
}) => (t) {
  final angle = math.pi * (leftward ? t : 1 - t);
  return centre + Offset(math.cos(angle), -math.sin(angle)) * radius;
};

/// A solid arch: a half circle on straight legs.
Outline solidArch(Rect bounds) {
  final radius = bounds.width / 2;
  final springing = bounds.top + radius;
  return Outline.spans([
    _line(bounds.bottomLeft, bounds.bottomRight),
    _line(bounds.bottomRight, Offset(bounds.right, springing)),
    _over(Offset(bounds.center.dx, springing), radius, leftward: true),
    _line(Offset(bounds.left, springing), bounds.bottomLeft),
  ]);
}

/// The same arch as a band [thickness] wide, matching [MarkOutlines.arch].
Outline hollowArch(Rect bounds, double thickness) {
  final radius = bounds.width / 2;
  final centre = Offset(bounds.center.dx, bounds.top + radius);
  final left = bounds.left + thickness;
  final right = bounds.right - thickness;
  return Outline.spans([
    _line(bounds.bottomLeft, Offset(left, bounds.bottom)),
    _line(Offset(left, bounds.bottom), Offset(left, centre.dy)),
    _over(centre, radius - thickness, leftward: false),
    _line(Offset(right, centre.dy), Offset(right, bounds.bottom)),
    _line(Offset(right, bounds.bottom), bounds.bottomRight),
    _line(bounds.bottomRight, Offset(bounds.right, centre.dy)),
    _over(centre, radius, leftward: true),
    _line(Offset(bounds.left, centre.dy), bounds.bottomLeft),
  ]);
}

/// A solid [bounds], with the corners of a [hollowArch] lying along its bottom.
Outline flatBar(Rect bounds) {
  final left = Offset(bounds.left + bounds.width / 4, bounds.bottom);
  final right = Offset(bounds.right - bounds.width / 4, bounds.bottom);
  return Outline.spans([
    _line(bounds.bottomLeft, left),
    _line(left, left),
    _line(left, right),
    _line(right, right),
    _line(right, bounds.bottomRight),
    _line(bounds.bottomRight, bounds.topRight),
    _line(bounds.topRight, bounds.topLeft),
    _line(bounds.topLeft, bounds.bottomLeft),
  ]);
}
