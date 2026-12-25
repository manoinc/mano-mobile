import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import '../openings/arco/opening_word.dart';
import 'palabras/opening_descriptor.dart';
import 'respiro/breathing_dots.dart';

/// Splash direction "Respiro" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningRespiro extends StatelessWidget {
  const ManoOpeningRespiro({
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

  static double _breath(OpeningClock clock) =>
      ManoMotion.travel.transform(clock.arriving(90, 520)) -
      ManoMotion.travel.transform(clock.arriving(580, 930));

  /// Solid in the first frame and in the still; dots in between.
  static double _solid(OpeningClock clock) =>
      math.max(1 - clock.arriving(0, 110), clock.arriving(890, 990)) *
      (1 - clock.opening(0, 90));

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1050),
    open: const Duration(milliseconds: 450),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: BreathingDots(
            flame: context.palette.flame,
            breath: _breath(clock),
            solid: _solid(clock),
            turn: clock.arrived / 1000,
            open: ManoMotion.travel.transform(clock.opening(40, 450)),
          ),
        ),
        OpeningDescriptor(
          text: descriptor,
          arrival: clock.arriving(890, 1050) * (1 - clock.opening(0, 90)),
          top: (screen) =>
              OpeningWord.boundsOn(screen, letters: 0).bottom + ManoSpacing.md,
        ),
      ],
    ),
    child: child,
  );
}
