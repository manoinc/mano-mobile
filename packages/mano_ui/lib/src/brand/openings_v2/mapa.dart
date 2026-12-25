import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'mapa/map_painter.dart';
import 'palabras/opening_descriptor.dart';

/// Splash direction "El mapa" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningMapa extends StatelessWidget {
  const ManoOpeningMapa({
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
    open: const Duration(milliseconds: 500),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: MapPainter(
            flame: context.palette.flame,
            clock: clock,
            ripple: ManoMotion.travel.transform(clock.opening(0, 500)),
          ),
        ),
        OpeningDescriptor(
          text: descriptor,
          plate: context.palette.flame,
          arrival: clock.arriving(720, 900) * (1 - clock.opening(0, 120)),
          top: (screen) => MapPainter.cornerOn(screen).dy + ManoSpacing.lg,
        ),
      ],
    ),
    child: child,
  );
}
