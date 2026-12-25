import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'ondas/ondas_descriptor.dart';
import 'ondas/ondas_painter.dart';

/// Splash direction "Toc con ondas" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningOndas extends StatelessWidget {
  const ManoOpeningOndas({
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

  /// Out fast and back slower, so each knock lands: 0, 1, 0.
  static double _knock(double t) => t < _hit
      ? ManoMotion.entrance.transform(t / _hit)
      : 1 - ManoMotion.travel.transform((t - _hit) / (1 - _hit));
  static const double _hit = 0.4;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 650),
    open: const Duration(milliseconds: 750),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) *
              ManoMotion.travel.transform(clock.opening(80, 750)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: OndasPainter(
            flame: context.palette.flame,
            // The second knock waits for the app, because its wave lets it in.
            knock: clock.opened > 0
                ? _knock(clock.opening(0, 140))
                : _knock(clock.arriving(100, 240)),
            ripple: clock.arriving(150, 650),
            clearing: clock.opening(50, 750),
          ),
        ),
        if (descriptor case final text?)
          OndasDescriptor(
            text,
            arrival: clock.arriving(440, 620),
            gone: clock.opening(0, 160),
          ),
      ],
    ),
    child: child,
  );
}
