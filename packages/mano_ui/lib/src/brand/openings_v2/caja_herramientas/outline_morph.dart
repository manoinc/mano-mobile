import 'dart:ui';

/// One outline turning into another: both resampled to the same number of
/// points, then interpolated point by point.
class OutlineMorph {
  OutlineMorph(this.from, this.to)
    : _start = _sample(from),
      _end = _aligned(_sample(to), _sample(from));

  final Path from;
  final Path to;
  final List<Offset> _start;
  final List<Offset> _end;

  static const int _points = 160;

  /// The shape at [t]; the untouched artwork at either end.
  Path at(double t) {
    if (t <= 0) return from;
    if (t >= 1) return to;
    return Path()..addPolygon([
      for (var i = 0; i < _points; i++) Offset.lerp(_start[i], _end[i], t)!,
    ], true);
  }

  /// Even steps along the longest contour, always the same way round.
  static List<Offset> _sample(Path path) {
    final outline = path.computeMetrics().reduce(
      (a, b) => a.length >= b.length ? a : b,
    );
    final points = [
      for (var i = 0; i < _points; i++)
        outline.getTangentForOffset(outline.length * i / _points)!.position,
    ];
    var area = 0.0;
    for (var i = 0; i < _points; i++) {
      final a = points[i];
      final b = points[(i + 1) % _points];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    return area >= 0 ? points : points.reversed.toList();
  }

  /// [points] started where they travel least, so nothing twists on the way.
  static List<Offset> _aligned(List<Offset> points, List<Offset> to) {
    var best = 0;
    var least = double.infinity;
    for (var shift = 0; shift < _points; shift++) {
      var distance = 0.0;
      for (var i = 0; i < _points; i += 4) {
        distance += (points[(i + shift) % _points] - to[i]).distanceSquared;
      }
      if (distance < least) {
        least = distance;
        best = shift;
      }
    }
    return [for (var i = 0; i < _points; i++) points[(i + best) % _points]];
  }
}
