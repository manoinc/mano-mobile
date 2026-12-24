import 'package:flutter/widgets.dart';

import '../../theme/mano_motion.dart';
import '../mano_doorway.dart';
import '../mano_opening.dart';
import 'cortina/opening_stage.dart';
import 'trazo/trazo_sketch.dart';

/// Splash direction "Trazo" (docs/design/splash-directions.md); same contract as [ManoOpening].
class ManoOpeningTrazo extends StatelessWidget {
  const ManoOpeningTrazo({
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

  static const Duration _draw = Duration(milliseconds: 1150);
  static const Duration _fade = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) => OpeningStage(
    arrival: _draw,
    departure: _fade,
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    scene: (context, arrived, left) => Opacity(
      opacity: 1 - left,
      child: _word(arrived * _draw.inMilliseconds),
    ),
    child: child,
  );

  Widget _word(double ms) => ms < TrazoSketch.filledAt
      ? TrazoSketch(ms: ms, measured: descriptor != null)
      : ManoDoorway(
          letters: span(ms, TrazoSketch.filledAt, 1150),
          open: 0,
          descriptor: descriptor,
          descriptorArrival: ManoMotion.entrance.transform(
            span(ms, 1000, 1150),
          ),
        );
}
