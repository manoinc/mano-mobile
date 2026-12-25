import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';

/// A mark on a flat ground, with the `m`'s door ready to be walked through as in La puerta.
class DoorScene extends StatelessWidget {
  const DoorScene({
    required this.ground,
    required this.mark,
    required this.paintMark,
    this.open = 0,
    this.descriptor,
    this.descriptorArrival = 0,
    super.key,
  });

  final Color ground;

  /// The mark's colour, which the door and [descriptor] share.
  final Color mark;

  /// Draws the mark; the canvas is already in wordmark units.
  final void Function(Canvas canvas) paintMark;

  /// How far through the door the camera is, 0 to 1.
  final double open;

  /// A second line under the mark, such as "Profesionales".
  final String? descriptor;

  /// How far through arriving [descriptor] is, 0 to 1.
  final double descriptorArrival;

  /// The descriptor is gone by here, before the camera has moved far.
  static const double _descriptorGone = 0.25;

  /// How far below its place the descriptor starts.
  static const double _descriptorRise = 8;

  /// The app's size when the door starts to open, as in La puerta.
  static const double _childFrom = 0.94;

  /// The app settling to full size while it is revealed.
  static Widget settle(double open, Widget child) => Transform.scale(
    scale: _childFrom + (1 - _childFrom) * ManoMotion.travel.transform(open),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final descriptor = this.descriptor;
    final arrival = ManoMotion.entrance.transform(descriptorArrival);

    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        if (screen.isEmpty) return const SizedBox.shrink();
        final camera = DoorCamera(screen: screen, letters: 0, open: open);

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _DoorPainter(camera, ground, mark, paintMark)),
            if (descriptor != null)
              Positioned(
                left: 0,
                right: 0,
                top:
                    camera.project(Offset.zero & kManoWordmarkSize).bottom +
                    ManoSpacing.md +
                    (1 - arrival) * _descriptorRise,
                child: Opacity(
                  opacity:
                      arrival * (1 - open / _descriptorGone).clamp(0.0, 1.0),
                  child: Text(
                    descriptor,
                    textAlign: TextAlign.center,
                    // Part of the lockup, so it scales with the logo, not the text setting.
                    textScaler: TextScaler.noScaling,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: mark),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DoorPainter extends CustomPainter {
  _DoorPainter(this.camera, this.ground, this.mark, this.paintMark);

  final DoorCamera camera;
  final Color ground;
  final Color mark;
  final void Function(Canvas canvas) paintMark;

  /// The door stays a block until it is big enough to see through.
  static const double _doorClearFrom = 0.4;
  static const double _doorClearUntil = 0.65;

  static final Path _door = manoWordmarkDoor();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = camera.scale;
    final origin = camera.origin;
    final screen = Rect.fromLTWH(
      -origin.dx / scale,
      -origin.dy / scale,
      size.width / scale,
      size.height / scale,
    );
    final open = camera.open;

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(origin.dx, origin.dy)
      ..scale(scale)
      ..save();
    if (open > 0) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(screen)
          ..addPath(_door, Offset.zero),
      );
    }
    canvas.drawRect(screen, Paint()..color = ground);
    paintMark(canvas);
    canvas.restore();

    final fill = (_doorClearUntil - open) / (_doorClearUntil - _doorClearFrom);
    if (open > 0 && fill > 0) {
      canvas.drawPath(
        _door,
        Paint()..color = mark.withValues(alpha: fill.clamp(0, 1)),
      );
    }
    canvas.restore();
  }

  // Only rebuilt by a tick of the clock, which always moves something.
  @override
  bool shouldRepaint(_DoorPainter old) => true;
}
