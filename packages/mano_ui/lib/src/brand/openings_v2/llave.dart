import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'llave/lock_painter.dart';
import 'puerta_casa/mark_view.dart';

/// Splash direction "La llave" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningLlave extends StatelessWidget {
  const ManoOpeningLlave({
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
    arrive: const Duration(milliseconds: 900),
    open: const Duration(milliseconds: 550),
    placeChild: (clock, child) =>
        settleApp(ManoMotion.travel.transform(clock.opening(0, 550)), child),
    scene: (clock) => MarkScene(
      view: (screen) => MarkView.between(
        MarkView.resting(screen),
        MarkView.spanning(screen, const Offset(231, 190), 0.6),
        ManoMotion.travel.transform(clock.arriving(60, 420)),
      ),
      painter: (view) => LockPainter(
        view: view,
        flame: context.palette.flame,
        keyhole: ManoMotion.entrance.transform(clock.arriving(200, 400)),
        slid: ManoMotion.entrance.transform(clock.arriving(220, 560)),
        turned: ManoMotion.travel.transform(clock.arriving(540, 760)),
        parted: ManoMotion.entrance.transform(clock.arriving(740, 900)),
        swing: math.pi / 2 * ManoMotion.travel.transform(clock.opening(0, 550)),
      ),
      descriptor: descriptor,
      arrival: ManoMotion.entrance.transform(clock.arriving(700, 900)),
      leaving: clock.opening(0, 120),
    ),
    child: child,
  );
}
