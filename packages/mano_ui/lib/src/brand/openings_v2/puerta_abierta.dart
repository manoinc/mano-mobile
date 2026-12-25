import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../mano_doorway.dart';
import '../mano_logo_paths.g.dart';
import '../openings/arco/opening_stage.dart';
import 'puerta_abierta/door_leaf.dart';
import 'puerta_casa/mark_view.dart';

/// Splash direction "Puerta en perspectiva" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningPuertaAbierta extends StatelessWidget {
  const ManoOpeningPuertaAbierta({
    required this.child,
    this.animate = true,
    this.ready = true,
    this.descriptor,
    this.onFirstFrame,
    super.key,
  });

  final Widget child;
  final bool animate;
  final bool ready;
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  /// How far the door swings, just past square on.
  static const double _wideOpen = math.pi * 0.62;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 550),
    open: const Duration(milliseconds: 750),
    placeChild: (clock, child) =>
        settleApp(ManoMotion.travel.transform(clock.opening(200, 750)), child),
    scene: (clock) => MarkScene(
      view: (screen) => MarkView.between(
        MarkView.between(
          MarkView.resting(screen),
          MarkView.spanning(screen, const Offset(231, 160), 0.86),
          ManoMotion.travel.transform(clock.arriving(60, 460)),
        ),
        MarkView.through(screen, DoorCamera.doorOpening),
        ManoMotion.travel.transform(clock.opening(200, 750)),
      ),
      painter: (view) => _SwingPainter(
        view: view,
        flame: context.palette.flame,
        knob: ManoMotion.entrance.transform(clock.arriving(340, 550)),
        swing: _wideOpen * ManoMotion.travel.transform(clock.opening(0, 520)),
        shade: 1 - clock.opening(160, 520),
      ),
      descriptor: descriptor,
      arrival: ManoMotion.entrance.transform(clock.arriving(340, 550)),
      leaving: clock.opening(0, 200),
    ),
    child: child,
  );
}

/// The `m` with its door on a hinge, and the shadow the door throws inside.
class _SwingPainter extends CustomPainter {
  _SwingPainter({
    required this.view,
    required this.flame,
    required this.knob,
    required this.swing,
    required this.shade,
  });

  final MarkView view;
  final Color flame;

  /// How far the knob has grown, 0 to 1: the hint that this is a door.
  final double knob;

  /// The angle the door has swung by.
  final double swing;

  /// How dark it still is behind the door, 1 to 0.
  final double shade;

  /// The even dark behind the door, and the deeper shadow beside the leaf.
  static const double _ambient = 0.35;
  static const double _cast = 0.75;

  static final Path _door = manoWordmarkDoor();
  static final Rect _bounds = _door.getBounds();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = view.visible(size);
    final leaf = DoorLeaf(
      shape: _door,
      bounds: _bounds,
      color: Colors.white,
      knobColor: flame,
    );

    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    view.apply(canvas);

    if (swing <= 0) {
      // Shut: solid, so no hairline of the app shows around the door.
      canvas.drawRect(screen, Paint()..color = flame);
    } else {
      _paintShadow(canvas, leaf);
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(screen)
          ..addPath(_door, Offset.zero),
        Paint()..color = flame,
      );
    }
    canvas.drawPath(markArch, Paint()..color = Colors.white);
    leaf.paint(canvas, swing, knob: knob);
    canvas.restore();
  }

  /// Darkest beside the leaf's free edge, gone by the far side of the doorway.
  void _paintShadow(Canvas canvas, DoorLeaf leaf) {
    if (shade <= 0) return;
    final edge = leaf
        .project(_bounds.centerRight, swing)
        .dx
        .clamp(_bounds.left, _bounds.right);
    canvas.drawRect(
      _bounds,
      Paint()
        ..shader =
            LinearGradient(
              colors: [
                ManoColors.scrim.withValues(alpha: _cast * shade),
                ManoColors.scrim.withValues(alpha: _ambient * shade),
              ],
            ).createShader(
              Rect.fromLTWH(edge, _bounds.top, _bounds.width * 0.7, 1),
            ),
    );
  }

  @override
  bool shouldRepaint(_SwingPainter old) =>
      old.view != view ||
      old.flame != flame ||
      old.knob != knob ||
      old.swing != swing ||
      old.shade != shade;
}
