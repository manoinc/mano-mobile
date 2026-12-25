import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'caja_herramientas/toolbox_painter.dart';
import 'cuadra/door_zoom.dart';
import 'cuadra/scene_descriptor.dart';

/// Splash direction "Caja de herramientas" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningCajaHerramientas extends StatelessWidget {
  const ManoOpeningCajaHerramientas({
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

  /// The lid flips past its stop and settles, then shuts once the box is empty.
  static double _lid(OpeningClock clock) =>
      Curves.easeOutBack.transform(clock.arriving(260, 460)) -
      ManoMotion.travel.transform(clock.arriving(680, 800));

  static ToolFlight _flight(OpeningClock clock, int tool) => (
    thrown: ManoMotion.entrance.transform(
      clock.arriving(320 + tool * 45, 700 + tool * 45),
    ),
    placed: ManoMotion.travel.transform(
      clock.arriving(760 + tool * 25, 1000 + tool * 25),
    ),
  );

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1100),
    open: const Duration(milliseconds: 450),
    placeChild: (clock, child) => Transform.scale(
      scale: DoorZoom.childScale(clock.opening(0, 450)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => CustomPaint(
            painter: ToolboxPainter(
              zoom: DoorZoom(
                screen: constraints.biggest,
                open: clock.opening(0, 450),
              ),
              palette: context.palette,
              boxed: ManoMotion.travel.transform(clock.arriving(60, 260)),
              lid: _lid(clock),
              door: ManoMotion.travel.transform(clock.arriving(800, 1060)),
              flights: [
                for (var i = 0; i < ToolboxPainter.tools; i++)
                  _flight(clock, i),
              ],
            ),
          ),
        ),
        if (descriptor case final descriptor?)
          SceneDescriptor(
            text: descriptor,
            arrival: clock.arriving(940, 1100),
            leaving: clock.opening(0, 120),
            belowMiddle: 48,
          ),
      ],
    ),
    child: child,
  );
}
