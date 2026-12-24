import 'package:flutter/widgets.dart';

import '../mano_opening.dart';

/// Splash direction "Casa por dentro" (docs/design/splash-directions-v2.md); same contract as [ManoOpening].
class ManoOpeningCasaIsometrica extends StatelessWidget {
  const ManoOpeningCasaIsometrica({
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
