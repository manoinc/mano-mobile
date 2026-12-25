import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../caja_herramientas/tool_shapes.dart';
import '../cuadra/door_zoom.dart';

/// Which way a house's width, depth and height run on screen.
class _Axes {
  const _Axes(this.origin, this.x, this.y, this.z);

  /// The foot of the front-left corner, from the middle of the screen.
  final Offset origin;
  final Offset x;
  final Offset y;
  final Offset z;

  static _Axes lerp(_Axes a, _Axes b, double t) => _Axes(
    Offset.lerp(a.origin, b.origin, t)!,
    Offset.lerp(a.x, b.x, t)!,
    Offset.lerp(a.y, b.y, t)!,
    Offset.lerp(a.z, b.z, t)!,
  );

  Offset at(double x, double y, double z) =>
      origin + this.x * x + this.y * y + this.z * z;
}

/// A house with its front off: the `m` tips over as that front wall, rooms pop
/// up behind it, and the wall closes back into the launch screen's `m`.
class DollhousePainter extends CustomPainter {
  DollhousePainter({
    required this.zoom,
    required this.palette,
    required this.face,
    required this.fallen,
    required this.pops,
  });

  static const int rooms = 4;

  final DoorZoom zoom;
  final ManoPalette palette;

  /// How face-on the house is: 1 is the launch screen, 0 is isometric.
  final double face;

  /// How far over the front wall lies: 0 shut, 1 flat on the ground.
  final double fallen;

  /// How far each room has popped in; past 1 is overshoot.
  final List<double> pops;

  // The house, in pixels.
  static const double _width = 190;
  static const double _depth = 84;
  static const double _storey = 78;

  /// How much bigger the `m` is on the wall than on the launch screen.
  static const double _logoOnWall = 1.2;

  static final double _logoScale = DoorZoom.launchScale * _logoOnWall;
  static const double _logoLift = 10;

  /// How far left of centre a tool hangs, clear of the next room's partition.
  static const double _shift = 13;

  static const _Axes _isometric = _Axes(
    Offset(-101, 66),
    Offset(0.92, 0.24),
    Offset(0.28, -0.34),
    Offset(0, -1),
  );

  /// Face-on, sized and placed so the wall's `m` is the launch screen's.
  static final _Axes _faceOn = _Axes(
    Offset(
      -_width / 2 / _logoOnWall,
      (kManoWordmarkSize.height * _logoScale / 2 + _logoLift) / _logoOnWall,
    ),
    const Offset(1 / _logoOnWall, 0),
    Offset.zero,
    const Offset(0, -1 / _logoOnWall),
  );

  static final Path _m = manoWordmarkM();

  static final List<Path> _tools = [
    ToolShapes.drop,
    ToolShapes.roller,
    ToolShapes.wrench,
    ToolShapes.plug,
  ];

  @override
  void paint(Canvas canvas, Size size) => zoom.paint(canvas, (canvas, view) {
    final axes = _Axes.lerp(_isometric, _faceOn, face);

    canvas
      ..drawRect(view, Paint()..color = palette.flame)
      ..translate(DoorZoom.middle.dx, DoorZoom.middle.dy)
      ..scale(1 / DoorZoom.launchScale);

    // Nearly face-on, only a hairline of the rooms would show round the wall.
    if (face < 0.94) {
      for (var i = 0; i < rooms; i++) {
        if (pops[i] > 0) _room(canvas, axes, i);
      }
    }
    _frontWall(canvas, axes);
  });

  void _room(Canvas canvas, _Axes axes, int index) {
    const width = _width / 2;
    final x0 = (index % 2) * width;
    final z0 = (index ~/ 2) * _storey;
    final x1 = x0 + width;
    final z1 = z0 + _storey;

    // Tones from the palette, so night falls on the house in dark mode.
    final wall = [
      palette.sand,
      palette.clay,
      palette.clay,
      palette.sand,
    ][index];
    final side = Color.lerp(wall, ManoColors.scrim, 0.14)!;
    final floor = Color.lerp(wall, ManoColors.scrim, 0.3)!;
    final tool = index == 0 || index == 3 ? palette.flame : Colors.white;

    // Pops up out of the middle of its own floor.
    final foot = axes.at((x0 + x1) / 2, _depth / 2, z0);
    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..scale(pops[index])
      ..translate(-foot.dx, -foot.dy);

    void face(List<Offset> corners, Color color) => canvas.drawPath(
      Path()..addPolygon(corners, true),
      Paint()..color = color,
    );

    face([
      axes.at(x0, 0, z0),
      axes.at(x1, 0, z0),
      axes.at(x1, _depth, z0),
      axes.at(x0, _depth, z0),
    ], floor);
    face([
      axes.at(x0, 0, z0),
      axes.at(x0, _depth, z0),
      axes.at(x0, _depth, z1),
      axes.at(x0, 0, z1),
    ], side);
    face([
      axes.at(x0, _depth, z0),
      axes.at(x1, _depth, z0),
      axes.at(x1, _depth, z1),
      axes.at(x0, _depth, z1),
    ], wall);

    // Downstairs, the floor above hides the top of the back wall.
    final headroom = index < 2 ? _storey + _depth * _isometric.y.dy : _storey;

    // The tool hangs on the back wall and skews with it.
    const size = 40.0;
    canvas
      ..save()
      ..transform(
        _onto(
          axes.at(
            (x0 + x1 - size) / 2 - _shift,
            _depth,
            z0 + (headroom + size) / 2,
          ),
          axes.x * (size / 100),
          axes.z * (-size / 100),
        ),
      )
      ..drawPath(_tools[index], Paint()..color = tool)
      ..restore();

    // The sawn edge, all the way round the opening.
    canvas
      ..drawPath(
        Path()..addPolygon([
          axes.at(x0, _depth, z1),
          axes.at(x0, 0, z1),
          axes.at(x0, 0, z0),
          axes.at(x1, 0, z0),
          axes.at(x1, _depth, z0),
          axes.at(x1, _depth, z1),
        ], true),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          // Thins out as the wall shuts, so it leaves no frame around the `m`.
          ..strokeWidth = 4 * (1 - this.face)
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  /// Hinged along the pavement; the `m` is painted on it.
  void _frontWall(Canvas canvas, _Axes axes) {
    final angle = fallen * math.pi / 2;
    final up = axes.z * math.cos(angle) - axes.y * math.sin(angle);
    final foot = axes.origin;

    canvas
      ..save()
      ..transform(_onto(foot, axes.x, -up))
      ..drawRect(
        const Rect.fromLTRB(0, -2 * _storey, _width, 0),
        Paint()..color = Color.lerp(palette.clay, palette.flame, face)!,
      )
      ..translate(
        _width / 2 - DoorZoom.middle.dx * _logoScale,
        -_logoLift - kManoWordmarkSize.height * _logoScale,
      )
      ..scale(_logoScale)
      ..drawPath(_m, Paint()..color = Colors.white)
      ..restore();
  }

  /// The matrix that lays a drawing's right and down along [right] and [down].
  static Float64List _onto(Offset origin, Offset right, Offset down) =>
      Float64List.fromList([
        right.dx, right.dy, 0, 0, //
        down.dx, down.dy, 0, 0,
        0, 0, 1, 0,
        origin.dx, origin.dy, 0, 1,
      ]);

  @override
  bool shouldRepaint(DollhousePainter old) =>
      old.zoom != zoom ||
      old.palette != palette ||
      old.face != face ||
      old.fallen != fallen ||
      !listEquals(old.pops, pops);
}
