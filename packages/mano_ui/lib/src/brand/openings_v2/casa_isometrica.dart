import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'casa_isometrica/dollhouse_painter.dart';
import 'cuadra/door_zoom.dart';
import 'cuadra/scene_descriptor.dart';

/// Splash direction "Casa por dentro" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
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

  /// The `m` tips over into the wall, and stands up again at the end.
  static double _face(OpeningClock clock) =>
      1 -
      ManoMotion.travel.transform(clock.arriving(60, 340)) +
      ManoMotion.travel.transform(clock.arriving(820, 1080));

  static double _fallen(OpeningClock clock) =>
      ManoMotion.travel.transform(clock.arriving(60, 340)) -
      ManoMotion.travel.transform(clock.arriving(740, 960));

  static double _pop(OpeningClock clock, int room) => Curves.easeOutBack
      .transform(clock.arriving(270 + room * 90, 490 + room * 90));

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 1080),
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
            painter: DollhousePainter(
              zoom: DoorZoom(
                screen: constraints.biggest,
                open: clock.opening(0, 450),
              ),
              palette: context.palette,
              face: _face(clock),
              fallen: _fallen(clock),
              pops: [
                for (var i = 0; i < DollhousePainter.rooms; i++) _pop(clock, i),
              ],
            ),
          ),
        ),
        if (descriptor case final descriptor?)
          SceneDescriptor(
            text: descriptor,
            arrival: clock.arriving(960, 1080),
            leaving: clock.opening(0, 120),
            belowMiddle: 48,
          ),
      ],
    ),
    child: child,
  );
}
