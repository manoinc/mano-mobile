import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'puerta_casa/house_painter.dart';
import 'puerta_casa/mark_view.dart';

/// Splash direction "La puerta se vuelve casa" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningPuertaCasa extends StatelessWidget {
  const ManoOpeningPuertaCasa({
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

  /// How far the house's door swings, just past square on.
  static const double _wideOpen = math.pi * 0.58;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 750),
    open: const Duration(milliseconds: 650),
    placeChild: (clock, child) =>
        settleApp(ManoMotion.travel.transform(clock.opening(120, 650)), child),
    scene: (clock) {
      final built = ManoMotion.travel.transform(clock.arriving(80, 520));

      return MarkScene(
        view: (screen) => MarkView.between(
          MarkView.between(
            MarkView.resting(screen),
            MarkView.spanning(screen, HousePainter.house.center, 0.66),
            built,
          ),
          MarkView.through(screen, HousePainter.doorway),
          ManoMotion.travel.transform(clock.opening(120, 650)),
        ),
        painter: (view) => HousePainter(
          view: view,
          flame: context.palette.flame,
          built: built,
          door: ManoMotion.entrance.transform(clock.arriving(440, 680)),
          swing: _wideOpen * ManoMotion.travel.transform(clock.opening(0, 400)),
          shade: 1 - clock.opening(120, 420),
        ),
        descriptor: descriptor,
        arrival: ManoMotion.entrance.transform(clock.arriving(520, 750)),
        leaving: clock.opening(0, 160),
      );
    },
    child: child,
  );
}
