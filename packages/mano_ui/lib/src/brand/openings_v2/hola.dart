import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../mano_doorway.dart';
import '../openings/arco/opening_stage.dart';
import 'hola/hola_painter.dart';

/// Splash direction "La mano que saluda" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningHola extends StatelessWidget {
  const ManoOpeningHola({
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

  /// The app's size when it starts to show, as in La puerta.
  static const double _childFrom = 0.94;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1080),
    open: const Duration(milliseconds: 500),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) *
              ManoMotion.travel.transform(clock.opening(80, 500)),
      child: child,
    ),
    scene: (clock) {
      // Skipped mid-wave, the hand still turns into the m before it opens.
      final home = math.max(
        ManoMotion.travel.transform(clock.arriving(820, 1040)),
        clock.opening(0, 90),
      );
      if (home >= 1 || clock.arrived <= 0) {
        return ManoDoorway(
          letters: 0,
          open: clock.opening(90, 500),
          descriptor: descriptor,
          descriptorArrival: clock.arriving(960, 1080),
        );
      }
      return CustomPaint(
        painter: HolaPainter(
          flame: context.palette.flame,
          fist: ManoMotion.travel.transform(clock.arriving(0, 170)),
          knock: math.max(
            _knock(clock.arriving(170, 280)),
            _knock(clock.arriving(290, 400)),
          ),
          palm: ManoMotion.entrance.transform(clock.arriving(400, 560)),
          wave: math.sin(clock.arriving(500, 860) * 4 * math.pi),
          home: home,
        ),
      );
    },
    child: child,
  );

  /// Out fast and back slower, so each knock lands: 0, 1, 0.
  static double _knock(double t) => t < _hit
      ? ManoMotion.entrance.transform(t / _hit)
      : 1 - ManoMotion.travel.transform((t - _hit) / (1 - _hit));
  static const double _hit = 0.4;
}
