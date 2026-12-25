import 'package:flutter/material.dart';

import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'gota/liquid_mark.dart';
import 'punto_m/door_scene.dart';

/// Splash direction "La gota" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningGota extends StatelessWidget {
  const ManoOpeningGota({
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

  /// Reduced motion keeps the native still, so its fade is the only change.
  static bool _still(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 980),
    open: const Duration(milliseconds: 520),
    placeChild: (clock, child) =>
        DoorScene.settle(clock.opening(100, 520), child),
    scene: (clock) {
      final palette = context.palette;
      if (_still(context)) {
        return DoorScene(
          ground: palette.flame,
          mark: Colors.white,
          paintMark: paintNativeMark,
          descriptor: descriptor,
          descriptorArrival: 1,
        );
      }
      final scene = DoorScene(
        ground: palette.sand,
        mark: palette.flame,
        open: clock.opening(100, 520),
        descriptor: descriptor,
        descriptorArrival: clock.arriving(800, 980),
        paintMark: (canvas) => paintLiquid(canvas, clock, flame: palette.flame),
      );
      // The ground is sand from here, so the status bar follows the theme.
      return AnnotatedRegion(
        value: statusBarOver(
          clock.arrived < kGroundClear
              ? Brightness.dark
              : Theme.of(context).brightness,
        ),
        child: scene,
      );
    },
    child: child,
  );
}
