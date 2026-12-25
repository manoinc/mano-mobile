import 'dart:ui';

/// One outline turning into another, point by point.
///
/// Both are cut at matching landmarks and resampled to the same count, so a
/// leg becomes an eave instead of sliding around the shape.
class OutlineMorph {
  OutlineMorph({
    required this.from,
    required List<Offset> fromMarks,
    required Path to,
    required List<Offset> toMarks,
  }) : assert(fromMarks.length == toMarks.length, 'landmarks come in pairs'),
       _from = _sample(from, fromMarks),
       _to = _sample(to, toMarks);

  final Path from;
  final List<Offset> _from;
  final List<Offset> _to;

  /// Points between one landmark and the next.
  static const int _perStretch = 32;

  /// The outline [t] of the way; exactly [from] at 0.
  Path at(double t) {
    if (t <= 0) return from;
    return Path()..addPolygon([
      for (var i = 0; i < _from.length; i++) Offset.lerp(_from[i], _to[i], t)!,
    ], true);
  }

  static List<Offset> _sample(Path path, List<Offset> marks) {
    final outline = path.computeMetrics().first;
    final length = outline.length;
    final cuts = [for (final mark in marks) _nearest(outline, mark)];

    return [
      for (var i = 0; i < cuts.length; i++)
        for (var step = 0; step < _perStretch; step++)
          outline
              .getTangentForOffset(
                (cuts[i] +
                        ((cuts[(i + 1) % cuts.length] - cuts[i]) % length) *
                            step /
                            _perStretch) %
                    length,
              )!
              .position,
    ];
  }

  /// How far along [outline] it passes closest to [mark].
  static double _nearest(PathMetric outline, Offset mark) {
    var best = 0.0;
    var distance = double.infinity;
    for (var along = 0.0; along < outline.length; along++) {
      final there =
          (outline.getTangentForOffset(along)!.position - mark).distanceSquared;
      if (there < distance) {
        distance = there;
        best = along;
      }
    }
    return best;
  }
}

/// A polygon with its corners softened by [radius].
Path softPolygon(List<Offset> corners, double radius) {
  final path = Path();
  for (var i = 0; i < corners.length; i++) {
    final corner = corners[i];
    final before = corners[(i - 1) % corners.length] - corner;
    final after = corners[(i + 1) % corners.length] - corner;
    final enter = corner + before / before.distance * radius;
    final leave = corner + after / after.distance * radius;
    i == 0 ? path.moveTo(enter.dx, enter.dy) : path.lineTo(enter.dx, enter.dy);
    path.quadraticBezierTo(corner.dx, corner.dy, leave.dx, leave.dy);
  }
  return path..close();
}
