import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'puerta_casa/mark_view.dart';
import 'rendija/light_painter.dart';

/// Splash direction "Luz por la rendija" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningRendija extends StatelessWidget {
  const ManoOpeningRendija({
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
    arrive: const Duration(milliseconds: 800),
    open: const Duration(milliseconds: 650),
    placeChild: (clock, child) =>
        settleApp(ManoMotion.travel.transform(clock.opening(0, 650)), child),
    scene: (clock) {
      final beam = LightBeam(
        ajar: ManoMotion.entrance.transform(clock.arriving(300, 800)),
        flung: ManoMotion.travel.transform(clock.opening(0, 650)),
      );

      return MarkScene(
        // Above the middle, to leave the light some floor to fall on.
        view: (screen) => MarkView.between(
          MarkView.resting(screen),
          MarkView.spanning(screen, const Offset(231, 330), 0.6),
          ManoMotion.travel.transform(clock.arriving(60, 460)),
        ),
        painter: (view) => LightPainter(
          view: view,
          flame: context.palette.flame,
          beam: beam,
          clearing: clock.opening(80, 420),
        ),
        descriptor: descriptor,
        arrival: ManoMotion.entrance.transform(clock.arriving(420, 700)),
        leaving: clock.opening(0, 180),
        light: beam.on,
      );
    },
    child: child,
  );
}
