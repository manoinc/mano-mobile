import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'martillo/martillo_descriptor.dart';
import 'martillo/martillo_painter.dart';

/// Splash direction "El martillo" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningMartillo extends StatelessWidget {
  const ManoOpeningMartillo({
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

  /// How much closer the camera leans in to watch the work.
  static const double _zoom = 1.6;

  static double _leaning(OpeningClock clock) =>
      1 + (_zoom - 1) * ManoMotion.travel.transform(clock.arriving(20, 280));

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 720),
    open: const Duration(milliseconds: 640),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) *
              ManoMotion.travel.transform(clock.opening(160, 640)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: MartilloPainter(
            flame: context.palette.flame,
            head: context.palette.ink,
            handle: context.palette.sand,
            zoom: _leaning(clock),
            clock: clock,
          ),
        ),
        if (descriptor case final text?)
          MartilloDescriptor(
            text,
            zoom: _leaning(clock),
            arrival: clock.arriving(540, 720),
            gone: clock.opening(40, 180),
          ),
      ],
    ),
    child: child,
  );
}
