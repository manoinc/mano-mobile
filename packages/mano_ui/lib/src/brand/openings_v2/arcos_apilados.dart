import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_palette.dart';
import '../openings/arco/opening_stage.dart';
import 'arcos_apilados/mark_descriptor.dart';
import 'arcos_apilados/outline.dart';
import 'arcos_apilados/through_door.dart';

/// Splash direction "Arcos apilados" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningArcosApilados extends StatelessWidget {
  const ManoOpeningArcosApilados({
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

  /// The app's size when the door starts to open, as in La puerta.
  static const double _childFrom = 0.94;

  static double _rise(double t) => ManoMotion.entrance.transform(t);
  static double _close(double t) => ManoMotion.travel.transform(t);

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 900),
    open: const Duration(milliseconds: 500),
    placeChild: (clock, child) => Transform.scale(
      scale:
          _childFrom +
          (1 - _childFrom) * ManoMotion.travel.transform(clock.opening(0, 500)),
      child: child,
    ),
    scene: (clock) => Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _ArchesPainter(
            palette: context.palette,
            rises: [
              _rise(clock.arriving(20, 420)),
              _rise(clock.arriving(130, 530)),
              _rise(clock.arriving(240, 640)),
            ],
            // The door first; the other two together, so the legs stay open.
            closes: [
              _close(clock.arriving(540, 860)),
              _close(clock.arriving(540, 860)),
              _close(clock.arriving(490, 810)),
            ],
            open: clock.opening(0, 500),
          ),
        ),
        MarkDescriptor(
          descriptor,
          arrival: clock.arriving(800, 900),
          leaving: clock.opening(0, 110),
        ),
      ],
    ),
    child: child,
  );
}

/// Clay, flame and sand arches that close into the `m`, its gap and its door.
class _ArchesPainter extends CustomPainter {
  _ArchesPainter({
    required this.palette,
    required this.rises,
    required this.closes,
    required this.open,
  });

  final ManoPalette palette;

  /// Outermost first: how far each has climbed, and closed into the `m`.
  final List<double> rises;
  final List<double> closes;

  /// How far through the door the camera is, 0 to 1.
  final double open;

  /// Each arch's radius, as a share of the screen's width.
  static const List<double> _radii = [0.46, 0.31, 0.16];

  /// Where their shared centre sits, as a share of the screen's height.
  static const double _centre = 0.52;

  static final List<Outline> _mark = [
    MarkOutlines.silhouette,
    // Reaches past the feet, so no white closes them off.
    MarkOutlines.counter.map(
      (point) => point.dy > 270 ? point + const Offset(0, 6) : point,
    ),
    MarkOutlines.door,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    paintThroughDoor(
      canvas,
      size,
      open: open,
      scene: () => _scene(canvas, size),
    );
  }

  void _scene(Canvas canvas, Size size) {
    final rest = restingMark(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.flame);

    // The launch still waits under the first arch, which climbs over it.
    if (closes.last <= 0) {
      for (final (i, outline) in _mark.indexed) {
        canvas.drawPath(
          outline.place(rest.origin, rest.scale).path,
          Paint()..color = i == 1 ? palette.flame : Colors.white,
        );
      }
    }

    final from = [palette.clay, palette.flame, palette.sand];
    final to = [Colors.white, palette.flame, Colors.white];
    for (var i = 0; i < _mark.length; i++) {
      if (rises[i] <= 0) continue;
      final radius = size.width * _radii[i];
      final crown = size.height * _centre - radius;
      final arch = solidArch(
        Rect.fromLTRB(
          size.width / 2 - radius,
          crown,
          size.width / 2 + radius,
          size.height * 1.05,
        ),
      ).place(Offset(0, (1 - rises[i]) * (size.height - crown)), 1);

      canvas.drawPath(
        Outline.lerp(
          arch,
          _mark[i].place(rest.origin, rest.scale),
          closes[i],
        ).path,
        Paint()..color = Color.lerp(from[i], to[i], closes[i])!,
      );
    }
  }

  @override
  bool shouldRepaint(_ArchesPainter old) =>
      old.palette != palette ||
      old.open != open ||
      !listEquals(old.rises, rises) ||
      !listEquals(old.closes, closes);
}
