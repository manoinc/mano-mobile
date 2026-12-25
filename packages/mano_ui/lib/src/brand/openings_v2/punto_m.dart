import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'punto_m/door_scene.dart';
import 'punto_m/punto_m_mark.dart';

/// Splash direction "Del punto a la m" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningPuntoM extends StatelessWidget {
  const ManoOpeningPuntoM({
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
    arrive: const Duration(milliseconds: 860),
    open: const Duration(milliseconds: 500),
    placeChild: (clock, child) =>
        DoorScene.settle(clock.opening(0, 500), child),
    scene: (clock) => DoorScene(
      ground: context.palette.flame,
      mark: Colors.white,
      open: clock.opening(0, 500),
      descriptor: descriptor,
      descriptorArrival: clock.arriving(680, 860),
      paintMark: (canvas) => canvas.drawPath(
        puntoMMark(
          gather: ManoMotion.travel.transform(clock.arriving(40, 200)),
          grow: ManoMotion.entrance.transform(clock.arriving(180, 380)),
          split: ManoMotion.travel.transform(clock.arriving(300, 560)),
          stretch: ManoMotion.travel.transform(clock.arriving(540, 800)),
          door: ManoMotion.entrance.transform(clock.arriving(660, 860)),
        ),
        Paint()..color = Colors.white,
      ),
    ),
    child: child,
  );
}
