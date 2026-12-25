import 'package:flutter/widgets.dart';

import '../../theme/mano_motion.dart';
import '../mano_doorway.dart';
import '../openings/arco/opening_stage.dart';
import 'hola_vecino/greeting.dart';

/// Splash direction "Hola, vecino" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningHolaVecino extends StatelessWidget {
  const ManoOpeningHolaVecino({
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

  static const int _arrive = 1090;

  /// The app's size when the door starts to open, as in La puerta.
  static const double _childFrom = 0.94;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: _arrive),
    open: const Duration(milliseconds: 450),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) * ManoMotion.travel.transform(clock.opening(0, 450)),
      child: child,
    ),
    scene: (clock) => clock.opened == 0 && clock.arrived < Greeting.wholeAt
        ? Greeting(clock: clock)
        : ManoDoorway(
            letters: 0,
            open: clock.opening(0, 450),
            descriptor: descriptor,
            descriptorArrival: ManoMotion.entrance.transform(
              clock.arriving(Greeting.wholeAt, _arrive),
            ),
          ),
    child: child,
  );
}
