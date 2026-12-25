import 'package:flutter/widgets.dart';

/// Two rows of flat-roofed houses along the bottom of the screen.
class RooftopsPainter extends CustomPainter {
  RooftopsPainter({
    required this.near,
    required this.far,
    required this.windows,
    required this.rise,
    required this.sink,
  });

  final Color near;
  final Color far;
  final Color windows;

  /// How far they have come up, and gone back down, 0 to 1.
  final double rise;
  final double sink;

  /// The tallest thing drawn, as a share of the screen's height.
  static const double _tallest = 0.3;

  /// The far row starts and ends further away, for depth.
  static const double _parallax = 1.5;

  // (width, height) shares of the screen, left to right.
  static const List<(double, double)> _farRow = [
    (0.2, 0.19),
    (0.16, 0.235),
    (0.24, 0.175),
    (0.18, 0.225),
    (0.22, 0.195),
  ];
  static const List<(double, double)> _nearRow = [
    (0.25, 0.14),
    (0.19, 0.18),
    (0.27, 0.115),
    (0.29, 0.16),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || rise <= 0 || sink >= 1) return;
    final down = (1 - rise + sink) * size.height * _tallest;

    canvas
      ..save()
      ..translate(0, down * _parallax);
    _row(canvas, size, _farRow, far);
    canvas
      ..restore()
      ..save()
      ..translate(0, down);
    _row(canvas, size, _nearRow, near);
    _details(canvas, size);
    canvas.restore();
  }

  void _row(Canvas canvas, Size size, List<(double, double)> row, Color color) {
    final path = Path();
    var left = 0.0;
    for (final (width, height) in row) {
      path.addRect(
        Rect.fromLTRB(
          left * size.width - 0.5,
          (1 - height) * size.height,
          (left + width) * size.width + 0.5,
          size.height,
        ),
      );
      left += width;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  /// A water tank, a parapet, a stairwell, an aerial and a few lit windows.
  void _details(Canvas canvas, Size size) {
    final unit = size.width / 100;
    Rect on(double left, double top, double width, double height) =>
        Rect.fromLTWH(
          left * unit,
          top * size.height,
          width * unit,
          height * unit,
        );
    final solid = Paint()..color = near;
    final lit = Paint()..color = windows;

    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          on(5, 0.86, 8, 7).shift(Offset(0, -8.5 * unit)),
          Radius.circular(1.2 * unit),
        ),
        solid,
      )
      ..drawRect(on(6, 0.86, 1, 2).shift(Offset(0, -2 * unit)), solid)
      ..drawRect(on(11, 0.86, 1, 2).shift(Offset(0, -2 * unit)), solid)
      ..drawRect(on(24, 0.82, 21, 2).shift(Offset(0, -1 * unit)), solid)
      ..drawRect(on(74, 0.84, 9, 7).shift(Offset(0, -6 * unit)), solid)
      ..drawRect(on(93, 0.84, 0.8, 11).shift(Offset(0, -11 * unit)), solid)
      ..drawRect(on(91, 0.84, 4.8, 0.8).shift(Offset(0, -9 * unit)), solid);

    for (final (left, top) in const [
      (7.0, 0.895),
      (29.0, 0.855),
      (37.0, 0.855),
      (37.0, 0.905),
      (52.0, 0.92),
      (78.0, 0.885),
      (87.0, 0.885),
    ]) {
      canvas.drawRect(on(left, top, 4, 5), lit);
    }
  }

  @override
  bool shouldRepaint(RooftopsPainter old) =>
      old.near != near ||
      old.far != far ||
      old.windows != windows ||
      old.rise != rise ||
      old.sink != sink;
}
