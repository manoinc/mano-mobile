import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'cuadra/scene_descriptor.dart';
import 'rodillo/roller_painter.dart';
import 'rodillo/roller_route.dart';

/// Splash direction "El rodillo" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningRodillo extends StatelessWidget {
  const ManoOpeningRodillo({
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
    arrive: const Duration(milliseconds: 420),
    open: const Duration(milliseconds: 1130),
    scene: (clock) => LayoutBuilder(
      builder: (context, constraints) {
        final route = RollerRoute(
          screen: constraints.biggest,
          entered: ManoMotion.entrance.transform(clock.arriving(80, 420)),
          dipped: ManoMotion.exit.transform(clock.opening(0, 130)),
          rolled: clock.opening(130, 1130),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: FlameStripesPainter(
                route: route,
                flame: context.palette.flame,
              ),
            ),
            if (descriptor case final descriptor?)
              ClipRect(
                clipper: _LastStripe(route),
                child: SceneDescriptor(
                  text: descriptor,
                  arrival: clock.arriving(160, 420),
                  belowMiddle: 48,
                ),
              ),
            CustomPaint(
              painter: RollerPainter(route: route, palette: context.palette),
            ),
          ],
        );
      },
    ),
    child: child,
  );
}

/// Whatever is written on the middle stripe is painted over with it.
class _LastStripe extends CustomClipper<Rect> {
  const _LastStripe(this.route);

  final RollerRoute route;

  @override
  Rect getClip(Size size) => route.unpainted.last;

  @override
  bool shouldReclip(_LastStripe old) => old.route != route;
}
