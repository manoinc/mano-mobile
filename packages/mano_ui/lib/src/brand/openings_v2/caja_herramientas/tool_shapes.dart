import 'dart:ui';

/// Flat tools in a 100 by 100 box, each a single silhouette.
abstract final class ToolShapes {
  static final Path hammer = _join([
    _bar(43, 20, 57, 100, 6),
    _polygon([
      (16, 14),
      (24, 6),
      (70, 6),
      (70, 0),
      (84, 0),
      (84, 36),
      (70, 36),
      (70, 30),
      (30, 30),
    ]),
  ]);

  static final Path wrench = Path.combine(
    PathOperation.difference,
    _join([
      Path()..addOval(const Rect.fromLTRB(26, 0, 74, 46)),
      _bar(41, 36, 59, 100, 9),
    ]),
    _bar(41, -10, 59, 22, 4),
  );

  static final Path screwdriver = _join([
    _bar(37, 0, 63, 42, 9),
    _bar(45, 36, 55, 88, 0),
    _polygon([(41, 84), (59, 84), (55, 100), (45, 100)]),
  ]);

  static final Path roller = _join([
    _bar(8, 4, 80, 34, 7),
    _bar(76, 14, 92, 22, 3),
    _bar(84, 14, 92, 54, 3),
    _bar(46, 46, 92, 54, 3),
    _bar(46, 46, 54, 66, 0),
    _bar(41, 60, 59, 100, 7),
  ]);

  static final Path brush = _join([
    _polygon([(28, 0), (72, 0), (74, 36), (26, 36)]),
    _bar(24, 32, 76, 48, 4),
    _polygon([
      (38, 46),
      (62, 46),
      (56, 66),
      (57, 94),
      (50, 100),
      (43, 94),
      (44, 66),
    ]),
  ]);

  static final Path drop = Path()
    ..moveTo(50, 2)
    ..cubicTo(56, 22, 82, 44, 82, 67)
    ..arcToPoint(const Offset(18, 67), radius: const Radius.circular(32))
    ..cubicTo(18, 44, 44, 22, 50, 2)
    ..close();

  static final Path bolt = _polygon([
    (58, 0),
    (20, 56),
    (46, 56),
    (38, 100),
    (80, 38),
    (54, 38),
  ]);

  static final Path plug = _join([
    _bar(32, 0, 42, 34, 4),
    _bar(58, 0, 68, 34, 4),
    Path()..addRRect(
      RRect.fromLTRBAndCorners(
        20,
        28,
        80,
        72,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
        bottomLeft: const Radius.circular(26),
        bottomRight: const Radius.circular(26),
      ),
    ),
    _bar(45, 66, 55, 100, 4),
  ]);

  static final Path key = Path.combine(
    PathOperation.difference,
    _join([
      Path()..addOval(const Rect.fromLTRB(28, 0, 72, 44)),
      _bar(45, 38, 55, 100, 3),
      _bar(50, 74, 70, 82, 2),
      _bar(50, 88, 66, 96, 2),
    ]),
    Path()..addOval(const Rect.fromLTRB(41, 11, 59, 29)),
  );

  static Path _bar(double l, double t, double r, double b, double radius) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)));

  static Path _polygon(List<(double, double)> points) =>
      Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true);

  static Path _join(List<Path> parts) =>
      parts.reduce((a, b) => Path.combine(PathOperation.union, a, b));
}
