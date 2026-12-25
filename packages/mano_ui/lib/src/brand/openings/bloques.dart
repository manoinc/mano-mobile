import 'package:flutter/widgets.dart';

import '../mano_opening.dart';
import 'bloques/bloques_site.dart';
import 'cortina/opening_stage.dart';

/// Splash direction "Bloque a bloque" (docs/design/splash-directions.md); same contract as [ManoOpening].
class ManoOpeningBloques extends StatelessWidget {
  const ManoOpeningBloques({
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

  static const Duration _build = Duration(milliseconds: 1000);
  static const Duration _fade = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) => OpeningStage(
    arrival: _build,
    departure: _fade,
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    scene: (context, arrived, left) => Opacity(
      opacity: 1 - left,
      child: BloquesSite(
        ms: arrived * _build.inMilliseconds,
        descriptor: descriptor,
      ),
    ),
    child: child,
  );
}
