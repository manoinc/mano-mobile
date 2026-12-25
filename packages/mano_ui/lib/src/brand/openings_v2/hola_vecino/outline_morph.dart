import 'dart:ui';

/// Turns one closed outline into another through matching points.
class OutlineMorph {
  OutlineMorph(Path from, Path to) : _from = _sample(from), _to = _sample(to) {
    _to = _aligned(_from, _to);
  }

  static const int _count = 120;

  final List<Offset> _from;
  List<Offset> _to;

  /// The outline [t] of the way across, 0 to 1.
  Path at(double t) => Path()
    ..addPolygon([
      for (var i = 0; i < _count; i++) Offset.lerp(_from[i], _to[i], t)!,
    ], true);

  /// Evenly spaced points around the first contour, always the same way round.
  static List<Offset> _sample(Path path) {
    final contour = path.computeMetrics().first;
    final points = [
      for (var i = 0; i < _count; i++)
        contour.getTangentForOffset(contour.length * i / _count)!.position,
    ];
    var area = 0.0;
    for (var i = 0; i < _count; i++) {
      final a = points[i];
      final b = points[(i + 1) % _count];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    return area < 0 ? points.reversed.toList() : points;
  }

  static Offset _centre(List<Offset> points) =>
      points.reduce((a, b) => a + b) / points.length.toDouble();

  /// [to], started from whichever point keeps the journey shortest.
  static List<Offset> _aligned(List<Offset> from, List<Offset> to) {
    final shift = _centre(from) - _centre(to);
    var best = double.infinity;
    var start = 0;
    for (var s = 0; s < _count; s++) {
      var travelled = 0.0;
      for (var i = 0; i < _count; i++) {
        travelled += (to[(i + s) % _count] + shift - from[i]).distanceSquared;
      }
      if (travelled < best) {
        best = travelled;
        start = s;
      }
    }
    return [for (var i = 0; i < _count; i++) to[(i + start) % _count]];
  }
}
