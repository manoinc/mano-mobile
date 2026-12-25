import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'llave_inglesa/llave_inglesa_descriptor.dart';
import 'llave_inglesa/llave_inglesa_painter.dart';

/// Splash direction "Llave inglesa" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningLlaveInglesa extends StatelessWidget {
  const ManoOpeningLlaveInglesa({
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

  /// How much closer the camera leans in to see the nut.
  static const double _zoom = 1.9;

  static double _leaning(OpeningClock clock) =>
      1 + (_zoom - 1) * ManoMotion.travel.transform(clock.arriving(40, 360));

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 560),
    open: const Duration(milliseconds: 700),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) * ManoMotion.travel.transform(clock.opening(0, 700)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: LlaveInglesaPainter(
            flame: context.palette.flame,
            steel: context.palette.ink,
            zoom: _leaning(clock),
            nut: ManoMotion.travel.transform(clock.arriving(100, 420)),
            grip: ManoMotion.entrance.transform(clock.arriving(240, 540)),
            firstTurn: ManoMotion.travel.transform(clock.opening(0, 330)),
            secondTurn: ManoMotion.travel.transform(clock.opening(340, 700)),
          ),
        ),
        if (descriptor case final text?)
          LlaveInglesaDescriptor(
            text,
            zoom: _leaning(clock),
            arrival: clock.arriving(380, 560),
            gone: clock.opening(0, 160),
          ),
      ],
    ),
    child: child,
  );
}
