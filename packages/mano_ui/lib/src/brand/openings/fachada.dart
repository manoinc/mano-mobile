import 'package:flutter/widgets.dart';

import '../../theme/mano_motion.dart';
import '../mano_opening.dart';
import 'cortina/opening_stage.dart';
import 'fachada/fachada_street.dart';

/// Splash direction "La fachada" (docs/design/splash-directions.md); same contract as [ManoOpening].
class ManoOpeningFachada extends StatelessWidget {
  const ManoOpeningFachada({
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

  static const Duration _pullBack = Duration(milliseconds: 800);
  static const Duration _streetLeaves = Duration(milliseconds: 600);

  @override
  Widget build(BuildContext context) => OpeningStage(
    arrival: _pullBack,
    departure: _streetLeaves,
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    // The app is the storey above the street, so one move brings both down.
    placeChild: (left, child) => FractionalTranslation(
      translation: Offset(0, ManoMotion.travel.transform(left) - 1),
      child: child,
    ),
    scene: (context, arrived, left) => FachadaStreet(
      ms: arrived * _pullBack.inMilliseconds,
      descriptor: descriptor,
      gone: ManoMotion.travel.transform(left),
    ),
    child: child,
  );
}
