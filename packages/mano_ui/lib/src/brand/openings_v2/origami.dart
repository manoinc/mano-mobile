import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'origami/envelope.dart';
import 'origami/folded_mark.dart';
import 'punto_m/door_scene.dart';

/// Splash direction "Origami" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningOrigami extends StatelessWidget {
  const ManoOpeningOrigami({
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
    arrive: const Duration(milliseconds: 960),
    open: const Duration(milliseconds: 480),
    placeChild: (clock, child) =>
        DoorScene.settle(clock.opening(0, 480), child),
    scene: (clock) => Envelope(
      open: ManoMotion.travel.transform(clock.opening(0, 480)),
      child: DoorScene(
        ground: context.palette.flame,
        mark: Colors.white,
        descriptor: descriptor,
        descriptorArrival: clock.arriving(780, 960),
        paintMark: (canvas) => paintFolds(canvas, clock),
      ),
    ),
    child: child,
  );
}
