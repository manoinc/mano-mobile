import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';

/// A door hung on its left edge that swings towards the camera.
class DoorLeaf {
  const DoorLeaf({
    required this.shape,
    required this.bounds,
    required this.color,
    required this.knobColor,
    this.crown = 0.12,
  });

  final Path shape;
  final Rect bounds;
  final Color color;
  final Color knobColor;

  /// How much of the height the rounded top takes before the free side is straight.
  final double crown;

  /// How strongly a point's nearness enlarges it, over the door's own width.
  static const double _perspective = 0.36;

  /// How dark the leaf gets when it is edge-on.
  static const double _shading = 0.3;

  // As shares of the door's width.
  static const double _thickness = 0.07;
  static const double _knobRadius = 0.055;
  static const double _knobInset = 0.16;

  double get _depth => _perspective / bounds.width;

  /// Where a point of the leaf shows once it has swung by [angle].
  Offset project(Offset point, double angle, {double behind = 0}) {
    final out = point.dx - bounds.left;
    final x = out * math.cos(angle) + behind * math.sin(angle);
    final z = behind * math.cos(angle) - out * math.sin(angle);
    final near = 1 + _depth * z;
    return Offset(
      bounds.left + x / near,
      bounds.center.dy + (point.dy - bounds.center.dy) / near,
    );
  }

  void paint(Canvas canvas, double angle, {double knob = 1}) {
    if (angle <= 0) {
      canvas.drawPath(shape, Paint()..color = color);
      _paintKnob(canvas, knob);
      return;
    }

    final turned = math.sin(angle);
    final swing = Matrix4.translationValues(bounds.left, bounds.center.dy, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, _depth))
      ..rotateY(angle)
      ..translateByDouble(-bounds.left, -bounds.center.dy, 0, 1);

    canvas
      ..save()
      ..transform(swing.storage)
      ..drawPath(
        shape,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Color.lerp(color, ManoColors.scrim, _shading * turned)!,
              Color.lerp(color, ManoColors.scrim, _shading * turned / 3)!,
            ],
          ).createShader(bounds),
      );
    // Past square on, only the back shows.
    if (angle < math.pi / 2) _paintKnob(canvas, knob);
    canvas
      ..restore()
      ..drawPath(
        _edge(angle),
        Paint()..color = Color.lerp(color, ManoColors.scrim, _shading)!,
      );
  }

  void _paintKnob(Canvas canvas, double knob) {
    if (knob <= 0) return;
    canvas.drawCircle(
      Offset(
        bounds.right - bounds.width * _knobInset,
        bounds.center.dy + bounds.height * 0.06,
      ),
      bounds.width * _knobRadius * knob,
      Paint()..color = knobColor,
    );
  }

  /// The leaf's thickness, seen along its free side.
  Path _edge(double angle) {
    final top = Offset(bounds.right, bounds.top + bounds.height * crown);
    final behind = bounds.width * _thickness;
    return Path()..addPolygon([
      project(top, angle),
      project(top, angle, behind: behind),
      project(bounds.bottomRight, angle, behind: behind),
      project(bounds.bottomRight, angle),
    ], true);
  }
}
