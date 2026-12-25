import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'cuadra/scene_descriptor.dart';
import 'ventanas/building_painter.dart';

/// Splash direction "Ventanas encendidas" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningVentanas extends StatelessWidget {
  const ManoOpeningVentanas({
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

  static double _light(OpeningClock clock, int window) {
    final from = 340 + BuildingPainter.lightingOrder.indexOf(window) * 48;
    return clock.arriving(from, from + 110);
  }

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1000),
    open: const Duration(milliseconds: 500),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: BuildingPainter(
            palette: context.palette,
            ground: ManoMotion.entrance.transform(clock.arriving(50, 280)),
            risen: ManoMotion.entrance.transform(clock.arriving(140, 480)),
            lights: [
              for (var i = 0; i < BuildingWindows.count; i++) _light(clock, i),
            ],
            glow: clock.arriving(800, 1000),
            seeThrough: clock.opening(0, 140),
            widen: ManoMotion.travel.transform(clock.opening(60, 500)),
          ),
        ),
        if (descriptor case final descriptor?)
          SceneDescriptor(
            text: descriptor,
            arrival: clock.arriving(420, 700),
            leaving: clock.opening(0, 120),
            belowMiddle: 52,
          ),
      ],
    ),
    child: child,
  );
}
