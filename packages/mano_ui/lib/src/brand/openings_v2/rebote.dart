import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'rebote/rebote_descriptor.dart';
import 'rebote/rebote_painter.dart';

/// Splash direction "Rebote" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningRebote extends StatelessWidget {
  const ManoOpeningRebote({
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
    arrive: const Duration(milliseconds: 840),
    open: const Duration(milliseconds: 680),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) *
              ManoMotion.travel.transform(clock.opening(160, 680)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: RebotePainter(flame: context.palette.flame, clock: clock),
        ),
        if (descriptor case final text?)
          ReboteDescriptor(
            text,
            arrival: clock.arriving(640, 820),
            gone: clock.opening(0, 140),
          ),
      ],
    ),
    child: child,
  );
}
