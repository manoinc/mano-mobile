import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../cuadra/door_zoom.dart';
import 'outline_morph.dart';
import 'tool_shapes.dart';

/// Where a tool is between the box, the air and the `m`, each 0 to 1.
typedef ToolFlight = ({double thrown, double placed});

/// The `m` turns into a toolbox; its tools fly out and become the `m`'s
/// strokes while the box shrinks into the door.
class ToolboxPainter extends CustomPainter {
  ToolboxPainter({
    required this.zoom,
    required this.palette,
    required this.boxed,
    required this.lid,
    required this.door,
    required this.flights,
  });

  static const int tools = 5;

  final DoorZoom zoom;
  final ManoPalette palette;

  /// How much of a toolbox the `m` is, 0 to 1.
  final double boxed;

  /// How far open the lid is, 0 to 1.
  final double lid;

  /// How far the empty box has shrunk into the door, 0 to 1.
  final double door;

  final List<ToolFlight> flights;

  // Everything here is in pixels from the middle of the screen.
  static const Rect _body = Rect.fromLTRB(-62, -14, 62, 46);
  static const Rect _lid = Rect.fromLTRB(-66, -36, 66, -14);
  static const Rect _handle = Rect.fromLTRB(-24, -50, 24, -30);
  static const Rect _latch = Rect.fromLTRB(-9, -20, 9, -2);

  /// Where the tools hang: an arc around the mouth of the box.
  static const Offset _mouth = Offset(0, -4);
  static const double _reach = 126;
  static const double _toolSize = 64;

  /// How far the lid turns: over and out of the tools' way.
  static const double _lidTurn = 3.22;

  static final Path _doorPath = _centred(manoWordmarkDoor());

  /// The `m` without its door.
  static final Path _arch = Path.combine(
    PathOperation.difference,
    _centred(manoWordmarkM()),
    _doorPath,
  );

  static final Path _bodyPath = Path()
    ..addRRect(RRect.fromRectAndRadius(_body, const Radius.circular(8)));
  static final Path _lidPath = Path.combine(
    PathOperation.union,
    Path()..addRRect(
      RRect.fromRectAndCorners(
        _lid,
        topLeft: const Radius.circular(12),
        topRight: const Radius.circular(12),
      ),
    ),
    Path()
      ..addRRect(RRect.fromRectAndRadius(_handle, const Radius.circular(8))),
  );

  static final OutlineMorph _toBox = OutlineMorph(
    _arch,
    Path.combine(PathOperation.union, _bodyPath, _lidPath),
  );
  static final OutlineMorph _toLatch = OutlineMorph(
    _doorPath,
    Path()..addRRect(RRect.fromRectAndRadius(_latch, const Radius.circular(3))),
  );
  static final OutlineMorph _toDoor = OutlineMorph(_bodyPath, _doorPath);

  /// The `m` cut into a leg, a shoulder, the dip, a shoulder and a leg.
  static final List<Path> _strokes = [
    for (final cut in const [
      Rect.fromLTRB(-10, 128, 120, 300),
      Rect.fromLTRB(-10, -10, 142, 130),
      Rect.fromLTRB(140, -10, 323, 190),
      Rect.fromLTRB(321, -10, 480, 130),
      Rect.fromLTRB(340, 128, 480, 300),
    ])
      Path.combine(
        PathOperation.intersect,
        _arch,
        _centred(Path()..addRect(cut)),
      ),
  ];

  /// Each tool, centred on nothing, on its way to its stroke of the `m`.
  static final List<OutlineMorph> _toStrokes = [
    for (final (i, tool) in [
      ToolShapes.screwdriver,
      ToolShapes.wrench,
      ToolShapes.roller,
      ToolShapes.hammer,
      ToolShapes.brush,
    ].indexed)
      OutlineMorph(
        tool.transform(
          (Matrix4.diagonal3Values(
            _toolSize / 100,
            _toolSize / 100,
            1,
          )..translateByDouble(-50, -50, 0, 1)).storage,
        ),
        _strokes[i].shift(-_strokes[i].getBounds().center),
      ),
  ];

  /// [path], from wordmark units to launch-screen pixels.
  static Path _centred(Path path) => path.transform(
    (Matrix4.diagonal3Values(DoorZoom.launchScale, DoorZoom.launchScale, 1)
          ..translateByDouble(-DoorZoom.middle.dx, -DoorZoom.middle.dy, 0, 1))
        .storage,
  );

  bool get _whole => boxed <= 0 || flights.every((f) => f.placed >= 1);

  @override
  void paint(Canvas canvas, Size size) => zoom.paint(canvas, (canvas, view) {
    canvas
      ..drawRect(view, Paint()..color = palette.flame)
      ..translate(DoorZoom.middle.dx, DoorZoom.middle.dy)
      ..scale(1 / DoorZoom.launchScale);
    final white = Paint()..color = Colors.white;

    if (_whole && (boxed <= 0 || door >= 1)) {
      // The artwork itself, with no seams between strokes.
      canvas
        ..drawPath(_arch, white)
        ..drawPath(_doorPath, white);
      return;
    }

    // Behind the box until they are thrown, so they come out of its mouth.
    if (door <= 0) _tools(canvas);
    if (boxed < 1) {
      canvas
        ..drawPath(_toBox.at(boxed), white)
        ..drawPath(
          _toLatch.at(boxed),
          Paint()..color = Color.lerp(Colors.white, palette.flame, boxed)!,
        );
    } else {
      _box(canvas, white);
    }
    if (door > 0) _tools(canvas);
  });

  void _box(Canvas canvas, Paint white) {
    if (door > 0) {
      canvas.drawPath(_toDoor.at(door), white);
      return;
    }
    // Hinged on its right end.
    canvas
      ..save()
      ..translate(_lid.right, _lid.bottom)
      ..rotate(lid * _lidTurn)
      ..translate(-_lid.right, -_lid.bottom)
      ..drawPath(_lidPath, white)
      ..drawRRect(
        RRect.fromRectAndRadius(_handle.deflate(6), const Radius.circular(3)),
        Paint()..color = palette.flame,
      )
      ..restore()
      ..drawPath(_bodyPath, white)
      ..drawPath(_toLatch.to, Paint()..color = palette.flame);
  }

  void _tools(Canvas canvas) {
    // Ink stays dark in both themes; the rest are white like the `m`.
    const tones = [
      Colors.white,
      ManoColors.scrim,
      Colors.white,
      ManoColors.scrim,
      Colors.white,
    ];
    for (var i = 0; i < tools; i++) {
      final (:thrown, :placed) = flights[i];
      if (thrown <= 0) continue;

      final angle = math.pi * (-0.87 + 0.74 * i / (tools - 1));
      final hung = _mouth + Offset.fromDirection(angle, _reach);
      // Straight up out of the box first, then outwards: an arc, not a ray.
      final flying = Offset(
        hung.dx * thrown * thrown,
        _mouth.dy + (hung.dy - _mouth.dy) * thrown,
      );
      final at = Offset.lerp(flying, _strokes[i].getBounds().center, placed)!;

      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate((angle + math.pi / 2) * thrown * (1 - placed))
        ..scale(0.5 + 0.5 * thrown)
        ..drawPath(
          _toStrokes[i].at(placed),
          Paint()..color = Color.lerp(tones[i], Colors.white, placed)!,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(ToolboxPainter old) =>
      old.zoom != zoom ||
      old.palette != palette ||
      old.boxed != boxed ||
      old.lid != lid ||
      old.door != door ||
      !listEquals(old.flights, flights);
}
