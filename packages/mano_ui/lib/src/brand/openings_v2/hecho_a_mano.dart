import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import '../openings/arco/opening_word.dart';
import 'hecho_a_mano/rubric.dart';
import 'hecho_a_mano/signature.dart';
import 'palabras/opening_descriptor.dart';

/// Splash direction "Hecho a mano" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningHechoAMano extends StatelessWidget {
  const ManoOpeningHechoAMano({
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
    arrive: const Duration(milliseconds: 1100),
    open: const Duration(milliseconds: 450),
    scene: (clock) => ClipPath(
      clipper: OutsideRubric(
        drawn: ManoMotion.entrance.transform(clock.opening(0, 220)),
        swell: ManoMotion.travel.transform(clock.opening(110, 450)),
        belowDescriptor: descriptor != null,
      ),
      child: ColoredBox(
        color: context.palette.flame,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Signature(
              launched: 1 - clock.arriving(0, 110),
              written: clock.arriving(90, 850),
              filled: clock.arriving(850, 1010),
            ),
            OpeningDescriptor(
              text: descriptor,
              arrival: clock.arriving(930, 1100),
              top: (screen) =>
                  OpeningWord.boundsOn(screen).bottom + ManoSpacing.md,
            ),
          ],
        ),
      ),
    ),
    child: child,
  );
}
