import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../cortina/opening_stage.dart';

/// The launch frame's `m` emptied to a tracing, drawn over in one line and
/// filled back in, [ms] into the sketch.
class TrazoSketch extends StatelessWidget {
  const TrazoSketch({required this.ms, required this.measured, super.key});

  final double ms;

  /// Whether the line leaves dimensions beside the `m`, like a plan.
  final bool measured;

  /// When the `m` is whole again, and exactly the launch frame.
  static const double filledAt = 900;

  static const double _emptyFrom = 60;
  static const double _emptied = 180;
  static const double _drawn = 700;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => CustomPaint(
      size: constraints.biggest,
      painter: _SketchPainter(
        camera: DoorCamera(screen: constraints.biggest, letters: 0, open: 0),
        ground: context.palette.flame,
        emptied: ManoMotion.entrance.transform(span(ms, _emptyFrom, _emptied)),
        line: ManoMotion.travel.transform(span(ms, _emptyFrom, _drawn)),
        filled: ManoMotion.entrance.transform(span(ms, _drawn, filledAt)),
        measured: measured,
      ),
    ),
  );
}

class _SketchPainter extends CustomPainter {
  _SketchPainter({
    required this.camera,
    required this.ground,
    required this.emptied,
    required this.line,
    required this.filled,
    required this.measured,
  });

  final DoorCamera camera;
  final Color ground;

  /// How far the launch frame's fill has drained, 0 to 1.
  final double emptied;

  /// How much of the outline is drawn, 0 to 1.
  final double line;

  /// How far the fill has come back, 0 to 1.
  final double filled;

  final bool measured;

  /// What is left of the fill to trace over.
  static const double _tracing = 0.16;

  /// The pen, in pixels, for the outline and for the dimensions.
  static const double _pen = 2.5;
  static const double _finePen = 1.5;

  /// How far from the `m` the dimensions stand, and half a tick.
  static const double _margin = 16;
  static const double _tick = 5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    if (size.isEmpty) return;

    final fill = 1 - emptied * (1 - filled) * (1 - _tracing);
    canvas
      ..save()
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.scale)
      ..drawPath(
        manoWordmarkM(),
        Paint()..color = Colors.white.withValues(alpha: fill),
      );
    if (line > 0 && filled < 1) {
      canvas.drawPath(_outline(line), _ink(_pen / camera.scale, 1 - filled));
    }
    canvas.restore();

    if (measured && filled < 1) _dimensions(canvas);
  }

  /// The first [t] of the arch and then the door, as one line.
  static Path _outline(double t) {
    final contours = manoWordmarkM().computeMetrics().toList();
    var left = t * contours.fold(0.0, (sum, contour) => sum + contour.length);

    final drawn = Path();
    for (final contour in contours) {
      if (left <= 0) break;
      drawn.addPath(contour.extractPath(0, left), Offset.zero);
      left -= contour.length;
    }
    return drawn;
  }

  /// The `m`'s height, then its width, each with a tick at both ends.
  void _dimensions(Canvas canvas) {
    final (left, right) = kManoWordmarkGlyphExtents.first;
    final m = camera.project(
      Rect.fromLTRB(left, 0, right, kManoWordmarkSize.height),
    );
    final height = m.topLeft - const Offset(_margin, 0);
    final width = m.bottomLeft + const Offset(0, _margin);

    _dimension(canvas, height, Offset(0, m.height), span(line, 0.1, 0.5));
    _dimension(canvas, width, Offset(m.width, 0), span(line, 0.5, 0.9));
  }

  void _dimension(Canvas canvas, Offset from, Offset run, double t) {
    if (t <= 0) return;
    final ink = _ink(_finePen, 0.8 * (1 - filled));
    final across = Offset(run.dy, run.dx) / run.distance * _tick;

    canvas
      ..drawLine(from, from + run * t, ink)
      ..drawLine(from - across, from + across, ink);
    if (t >= 1) {
      canvas.drawLine(from + run - across, from + run + across, ink);
    }
  }

  static Paint _ink(double width, double alpha) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = Colors.white.withValues(alpha: alpha);

  @override
  bool shouldRepaint(_SketchPainter old) =>
      old.camera.screen != camera.screen ||
      old.ground != ground ||
      old.emptied != emptied ||
      old.line != line ||
      old.filled != filled ||
      old.measured != measured;
}
