import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'cuadra/door_zoom.dart';
import 'cuadra/scene_descriptor.dart';
import 'cuadra/street_painter.dart';

/// Splash direction "La cuadra" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningCuadra extends StatelessWidget {
  const ManoOpeningCuadra({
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

  /// Also lights the neighbours' doors: a provider's clients.
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  /// How far house [index] still has to go; they brake one after another.
  static double _slide(OpeningClock clock, int index) {
    final from = 80 + index * 35;
    return 1 - ManoMotion.entrance.transform(clock.arriving(from, from + 460));
  }

  double _neighbourLight(OpeningClock clock, int index) => descriptor == null
      ? 0
      : clock.arriving(640 + index * 35, 720 + index * 35);

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 900),
    open: const Duration(milliseconds: 500),
    placeChild: (clock, child) => Transform.scale(
      scale: DoorZoom.childScale(clock.opening(0, 500)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => CustomPaint(
            painter: StreetPainter(
              zoom: DoorZoom(
                screen: constraints.biggest,
                back: ManoMotion.travel.transform(clock.arriving(60, 560)),
                open: clock.opening(0, 500),
              ),
              palette: context.palette,
              slides: [
                for (var i = 0; i < StreetPainter.houses; i++) _slide(clock, i),
              ],
              dusk: clock.arriving(340, 520),
              light: ManoMotion.entrance.transform(clock.arriving(680, 880)),
              neighbourLights: [
                for (var i = 0; i < StreetPainter.houses; i++)
                  _neighbourLight(clock, i),
              ],
            ),
          ),
        ),
        if (descriptor case final descriptor?)
          SceneDescriptor(
            text: descriptor,
            arrival: clock.arriving(560, 800),
            leaving: clock.opening(0, 120),
            belowMiddle: 200,
          ),
      ],
    ),
    child: child,
  );
}
