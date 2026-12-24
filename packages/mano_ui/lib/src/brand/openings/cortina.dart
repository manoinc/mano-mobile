import 'package:flutter/widgets.dart';

import '../../theme/mano_motion.dart';
import '../mano_opening.dart';
import 'cortina/cortina_shutter.dart';
import 'cortina/opening_stage.dart';

/// Splash direction "Cortina" (docs/design/splash-directions.md); same contract as [ManoOpening].
class ManoOpeningCortina extends StatelessWidget {
  const ManoOpeningCortina({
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

  static const Duration _arrival = Duration(milliseconds: 600);
  static const Duration _lift = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) => OpeningStage(
    arrival: _arrival,
    departure: _lift,
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    scene: (context, arrived, left) {
      final ms = arrived * _arrival.inMilliseconds;
      return CortinaShutter(
        letters: span(ms, 120, 500),
        lift: ManoMotion.travel.transform(left),
        descriptor: descriptor,
        descriptorArrival: ManoMotion.entrance.transform(span(ms, 330, 580)),
      );
    },
    child: child,
  );
}
