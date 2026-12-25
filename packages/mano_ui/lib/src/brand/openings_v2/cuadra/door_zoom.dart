import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../mano_doorway.dart';
import '../../mano_lockup.dart';
import '../../mano_logo_paths.g.dart';

/// The camera on a scene drawn around the launch screen's `m`, in wordmark
/// units: it can step back for a wider view, then go in through the door.
@immutable
class DoorZoom {
  const DoorZoom({required this.screen, this.back = 0, this.open = 0});

  final Size screen;

  /// How far the camera has stepped back, 0 to 1.
  final double back;

  /// How far through the door the camera is, 0 to 1.
  final double open;

  /// Pixels per wordmark unit in the phone's own launch screen.
  static final double launchScale =
      ManoLockup.preferredOpeningHeight / kManoWordmarkSize.height;

  /// The middle of the `m`, which the launch screen centres.
  static final Offset middle = Offset(
    (kManoWordmarkGlyphExtents.first.$1 + kManoWordmarkGlyphExtents.first.$2) /
        2,
    kManoWordmarkSize.height / 2,
  );

  /// How small the `m` gets, and how far down the screen it moves, in the wide view.
  static const double _farScale = 0.6;
  static const double _farDrop = 0.1;

  /// The door is white until it is big enough to see through.
  static const double _clearFrom = 0.4;
  static const double _clearUntil = 0.65;

  static final Path _door = manoWordmarkDoor();

  double get _resting => launchScale * (1 + (_farScale - 1) * back);

  double get _approach =>
      math.max(
        screen.width / DoorCamera.doorOpening.width,
        screen.height / DoorCamera.doorOpening.height,
      ) /
      _resting;

  /// Pixels per wordmark unit.
  double get scale =>
      _resting *
      math.pow(_approach, ManoMotion.travel.transform(open)).toDouble();

  /// Where the wordmark's top-left corner lands on screen.
  Offset get origin {
    final centre = screen.center(Offset.zero);
    final resting =
        centre + Offset(0, screen.height * _farDrop * back) - middle * _resting;
    if (open <= 0) return resting;

    // One fixed point on screen, chosen so the door ends dead centre.
    final doorway = DoorCamera.doorOpening.center;
    final door = resting + doorway * _resting;
    final focus = (door * _approach - centre) / (_approach - 1);
    return focus + (door - focus) * (scale / _resting) - doorway * scale;
  }

  /// What the camera sees, in wordmark units.
  Rect get view => -origin / scale & screen / scale;

  /// The app's size behind the door, as in La puerta.
  static double childScale(double open) =>
      0.94 + 0.06 * ManoMotion.travel.transform(open);

  /// Draws [art] in wordmark units, with the door cut out once it is opening.
  void paint(Canvas canvas, void Function(Canvas canvas, Rect view) art) {
    if (screen.isEmpty) return;
    final view = this.view;
    canvas
      ..save()
      ..clipRect(Offset.zero & screen)
      ..translate(origin.dx, origin.dy)
      ..scale(scale)
      ..save();
    if (open > 0) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(view.inflate(1))
          ..addPath(_door, Offset.zero),
      );
    }
    art(canvas, view);
    canvas.restore();

    final fill = (_clearUntil - open) / (_clearUntil - _clearFrom);
    if (open > 0 && fill > 0) {
      canvas.drawPath(
        _door,
        Paint()..color = Colors.white.withValues(alpha: math.min(1, fill)),
      );
    }
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is DoorZoom &&
      other.screen == screen &&
      other.back == back &&
      other.open == open;

  @override
  int get hashCode => Object.hash(screen, back, open);
}
