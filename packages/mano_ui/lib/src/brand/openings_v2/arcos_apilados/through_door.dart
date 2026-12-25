import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';

/// Where the `m` rests on [screen]: the phone's own launch screen.
DoorCamera restingMark(Size screen) =>
    DoorCamera(screen: screen, letters: 0, open: 0);

/// Paints [scene], drawn around the resting `m`, while La puerta's camera walks
/// through its door onto the app.
void paintThroughDoor(
  Canvas canvas,
  Size size, {
  required double open,
  required void Function() scene,
}) {
  if (open <= 0) return scene();

  final rest = restingMark(size);
  final camera = DoorCamera(screen: size, letters: 0, open: open);
  final door = manoWordmarkDoor().transform(
    (Matrix4.translationValues(
      camera.origin.dx,
      camera.origin.dy,
      0,
    )..scaleByDouble(camera.scale, camera.scale, 1, 1)).storage,
  );
  final zoom = camera.scale / rest.scale;
  final shift = camera.origin - rest.origin * zoom;

  canvas
    ..save()
    ..clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(size.longestSide))
        ..addPath(door, Offset.zero),
    )
    ..translate(shift.dx, shift.dy)
    ..scale(zoom);
  scene();
  canvas.restore();

  // White until the door is big enough to see through, as in La puerta.
  final veil = (_clearUntil - open) / (_clearUntil - _clearFrom);
  if (veil > 0) {
    canvas.drawPath(
      door,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: math.min(1, veil)),
    );
  }
}

const double _clearFrom = 0.4;
const double _clearUntil = 0.65;
