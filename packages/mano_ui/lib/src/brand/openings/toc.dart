import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../mano_doorway.dart';
import '../mano_logo_paths.g.dart';
import 'arco/opening_stage.dart';

/// Splash direction "Toc, toc" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningToc extends StatelessWidget {
  const ManoOpeningToc({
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

  /// Read out, but not drawn: having one means the `m` does the knocking.
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  /// The app's size when the door starts to open, as in La puerta.
  static const double _childFrom = 0.94;

  /// Out fast and back slower, so each knock lands: 0, 1, 0.
  static double _knock(double t) => t < _hit
      ? ManoMotion.entrance.transform(t / _hit)
      : 1 - ManoMotion.travel.transform((t - _hit) / (1 - _hit));
  static const double _hit = 0.4;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 550),
    open: const Duration(milliseconds: 450),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) *
              ManoMotion.travel.transform(clock.opening(80, 450)),
      child: child,
    ),
    scene: (clock) => CustomPaint(
      painter: _KnockPainter(
        flame: context.palette.flame,
        knock: math.max(
          _knock(clock.arriving(150, 270)),
          _knock(clock.arriving(330, 450)),
        ),
        wholeMark: descriptor != null,
        drop: ManoMotion.exit.transform(clock.opening(0, 300)),
        open: clock.opening(80, 450),
        shade: clock.opened == 0 ? 0 : 1 - clock.opening(120, 330),
      ),
    ),
    child: child,
  );
}

/// The `m` with a door that knocks, then falls away from what is behind it.
class _KnockPainter extends CustomPainter {
  _KnockPainter({
    required this.flame,
    required this.knock,
    required this.wholeMark,
    required this.drop,
    required this.open,
    required this.shade,
  });

  final Color flame;

  /// How far into a knock, 0 to 1 and back.
  final double knock;

  /// The provider knocks with the `m`; the requester's door is knocked on.
  final bool wholeMark;

  /// How far the door has fallen, 0 to 1.
  final double drop;

  /// How far through the doorway the camera is, 0 to 1.
  final double open;

  /// How dark it still is behind the door; without it a white app hides the drop.
  final double shade;

  /// Logical pixels a knock moves things.
  static const double _knockBy = 5;

  static final Path _door = manoWordmarkDoor();
  static final Path _arch = Path.combine(
    PathOperation.difference,
    manoWordmarkM(),
    _door,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final camera = DoorCamera(screen: size, letters: 0, open: open);
    final scale = camera.scale;
    final origin = camera.origin;
    final screen = Rect.fromLTWH(
      -origin.dx / scale,
      -origin.dy / scale,
      size.width / scale,
      size.height / scale,
    );
    final white = Paint()..color = Colors.white;
    final knocked = Offset(0, -knock * _knockBy / scale);

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(origin.dx, origin.dy)
      ..scale(scale);

    if (shade <= 0 && open <= 0) {
      // Shut: solid, so no hairline of the app shows around the door.
      canvas.drawRect(screen, Paint()..color = flame);
    } else {
      canvas
        ..drawPath(
          _door,
          Paint()..color = ManoColors.scrim.withValues(alpha: shade),
        )
        ..drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(screen)
            ..addPath(_door, Offset.zero),
          Paint()..color = flame,
        );
    }

    // Falls clear of the bottom edge, however close the camera is.
    final fallen = Offset(0, drop * (screen.bottom - _door.getBounds().top));
    canvas
      ..drawPath(_arch.shift(wholeMark ? knocked : Offset.zero), white)
      ..drawPath(_door.shift(knocked + fallen), white)
      ..restore();
  }

  @override
  bool shouldRepaint(_KnockPainter old) =>
      old.flame != flame ||
      old.knock != knock ||
      old.wholeMark != wholeMark ||
      old.drop != drop ||
      old.open != open ||
      old.shade != shade;
}
