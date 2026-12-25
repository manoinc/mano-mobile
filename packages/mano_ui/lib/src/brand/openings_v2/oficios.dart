import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../openings/arco/opening_stage.dart';
import 'oficios/trade_outlines.dart';
import 'punto_m/door_scene.dart';

/// Splash direction "Oficio tras oficio" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningOficios extends StatelessWidget {
  const ManoOpeningOficios({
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

  /// One change of trade, and when the first one starts.
  static const int _step = 150;
  static const int _from = 60;

  /// How many outlines in the clock is; each one lands before the next leaves.
  static double _trade(OpeningClock clock) {
    var trade = 0.0;
    for (var i = 0; i < kTradeChanges; i++) {
      final start = _from + i * _step;
      trade += ManoMotion.entrance.transform(
        clock.arriving(start, start + _step),
      );
    }
    return trade;
  }

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 850),
    open: const Duration(milliseconds: 500),
    placeChild: (clock, child) =>
        DoorScene.settle(clock.opening(0, 500), child),
    scene: (clock) => DoorScene(
      ground: context.palette.flame,
      mark: Colors.white,
      open: clock.opening(0, 500),
      descriptor: descriptor,
      descriptorArrival: clock.arriving(670, 850),
      paintMark: (canvas) => canvas.drawPath(
        tradeMark(_trade(clock)),
        Paint()..color = Colors.white,
      ),
    ),
    child: child,
  );
}
