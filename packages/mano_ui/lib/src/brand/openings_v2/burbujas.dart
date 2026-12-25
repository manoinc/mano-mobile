import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'burbujas/bubble_field.dart';
import 'punto_m/door_scene.dart';

/// Splash direction "Burbujas" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningBurbujas extends StatelessWidget {
  const ManoOpeningBurbujas({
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

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1000),
    open: const Duration(milliseconds: 460),
    placeChild: (clock, child) =>
        DoorScene.settle(clock.opening(0, 460), child),
    scene: (clock) => ClipPath(
      clipper: BubbleHole(ManoMotion.travel.transform(clock.opening(0, 460))),
      child: DoorScene(
        ground: context.palette.flame,
        mark: Colors.white,
        descriptor: descriptor,
        descriptorArrival: clock.arriving(820, 1000),
        paintMark: (canvas) => paintBubbles(
          canvas,
          clock,
          tones: [
            context.palette.sand,
            context.palette.clay,
            context.palette.ink,
            context.palette.stone,
          ],
        ),
      ),
    ),
    child: child,
  );
}
