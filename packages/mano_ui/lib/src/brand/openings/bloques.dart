import 'package:flutter/widgets.dart';

import '../mano_opening.dart';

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

  // shortcut: placeholder that reuses La puerta until this direction is built.
  @override
  Widget build(BuildContext context) => ManoOpening(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    child: child,
  );
}
