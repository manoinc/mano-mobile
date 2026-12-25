import 'package:flutter/widgets.dart';

import '../../theme/mano_motion.dart';
import '../openings/arco/opening_stage.dart';
import 'palabras/word_reel.dart';

/// Splash direction "Palabra por palabra" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningPalabras extends StatelessWidget {
  const ManoOpeningPalabras({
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

  static double _leave(OpeningClock clock) =>
      ManoMotion.travel.transform(clock.opening(0, 450));

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1000),
    open: const Duration(milliseconds: 450),
    // The app is the reel's last word: it pushes the flame up and off.
    placeChild: (clock, child) => FractionalTranslation(
      translation: Offset(0, 1 - _leave(clock)),
      child: child,
    ),
    scene: (clock) => FractionalTranslation(
      translation: Offset(0, -_leave(clock)),
      child: WordReel(
        position: WordReel.positionAt(clock.arrived),
        descriptor: descriptor,
        descriptorArrival: clock.arriving(820, 1000),
      ),
    ),
    child: child,
  );
}
