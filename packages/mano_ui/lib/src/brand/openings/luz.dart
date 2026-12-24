import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../mano_doorway.dart';
import 'arco/opening_stage.dart';
import 'arco/opening_word.dart';

/// Splash direction "Se prende la luz" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningLuz extends StatelessWidget {
  const ManoOpeningLuz({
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

  /// The mark with the lights out.
  static const Color _dim = Color(0x47FFFFFF);

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 950),
    open: const Duration(milliseconds: 200),
    scene: (clock) {
      // The phone's still is lit, so the house has to go dark first.
      final out = ManoMotion.entrance.transform(clock.arriving(40, 160));
      final lit = ManoMotion.entrance.transform(clock.arriving(250, 550));

      return Opacity(
        opacity: 1 - clock.opening(0, 200),
        child: CustomPaint(
          painter: _LampPainter(
            flame: context.palette.flame,
            out: out,
            // The provider lights the mark and keeps the dark.
            glow: descriptor == null ? lit : 0,
          ),
          child: OpeningWord(
            color: Color.lerp(
              Color.lerp(Colors.white, _dim, out),
              Colors.white,
              lit,
            )!,
            letters: clock.arriving(550, 930),
            descriptor: descriptor,
            descriptorArrival: clock.arriving(780, 950),
          ),
        ),
      );
    },
    child: child,
  );
}

/// Flame going dark, then a lamp behind the `m`'s door filling the screen.
class _LampPainter extends CustomPainter {
  _LampPainter({required this.flame, required this.out, required this.glow});

  final Color flame;
  final double out;
  final double glow;

  /// The part of the glow that is full flame; the rest falls off to dark.
  static const double _core = 0.55;

  /// The door is a little off centre, so a corner is a little further.
  static const double _margin = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = Offset.zero & size;

    // The ink that is the same in both modes; the palette's turns pale in dark.
    final ground = Color.lerp(flame, ManoColors.scrim, out)!;
    canvas.drawRect(screen, Paint()..color = glow >= 1 ? flame : ground);
    if (glow <= 0 || glow >= 1) return;

    final door = DoorCamera(
      screen: size,
      letters: 0,
      open: 0,
    ).project(DoorCamera.doorOpening).center;
    // Full flame gets to the furthest corner just as the lamp settles.
    final corner = size.bottomRight(Offset.zero).distance / 2;
    final reach = corner * _margin / _core * glow;
    canvas.drawRect(
      screen,
      Paint()
        ..shader = RadialGradient(
          colors: [flame, flame, flame.withValues(alpha: 0)],
          stops: const [0, _core, 1],
        ).createShader(Rect.fromCircle(center: door, radius: reach)),
    );
  }

  @override
  bool shouldRepaint(_LampPainter old) =>
      old.flame != flame || old.out != out || old.glow != glow;
}
