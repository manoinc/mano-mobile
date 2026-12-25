import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_palette.dart';
import '../mano_logo_paths.g.dart';
import '../openings/arco/opening_stage.dart';
import 'arcos_apilados/mark_descriptor.dart';
import 'arcos_apilados/outline.dart';
import 'arcos_apilados/through_door.dart';

/// Splash direction "El puente" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningPuente extends StatelessWidget {
  const ManoOpeningPuente({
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

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 840),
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
          painter: _BridgePainter(
            flame: context.palette.flame,
            still: 1 - clock.arriving(0, 110),
            swing: ManoMotion.travel.transform(clock.arriving(0, 400)),
            jolt: math.sin(math.pi * clock.arriving(400, 500)),
            close: ManoMotion.travel.transform(clock.arriving(490, 750)),
            pier: ManoMotion.entrance.transform(clock.arriving(640, 810)),
            open: clock.opening(0, 500),
          ),
        ),
        MarkDescriptor(
          descriptor,
          arrival: clock.arriving(680, 840),
          leaving: clock.opening(0, 110),
        ),
      ],
    ),
    child: child,
  );
}

/// Two halves of an arch, hinged at the screen's bottom corners.
class _BridgePainter extends CustomPainter {
  _BridgePainter({
    required this.flame,
    required this.still,
    required this.swing,
    required this.jolt,
    required this.close,
    required this.pier,
    required this.open,
  });

  final Color flame;

  /// How much of the launch screen's `m` is left, 1 to 0.
  final double still;

  /// How far up the halves have swung, 0 to 1.
  final double swing;

  /// The knock of the two halves meeting, 0 to 1 and back.
  final double jolt;

  /// The whole bridge closing into the `m`, 0 to 1.
  final double close;

  /// The `m`'s door standing up between its legs, 0 to 1.
  final double pier;

  /// How far through the door the camera is, 0 to 1.
  final double open;

  // Shares of the screen's width, and of its height for the crown.
  static const double _margin = 0.06;
  static const double _thickness = 0.17;
  static const double _crown = 0.27;

  /// Down on its side, a half is past the edge of the screen.
  static const double _lowered = math.pi / 2;
  static const double _joltBy = 9;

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
    final white = Paint()..color = Colors.white;
    final rest = restingMark(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = flame);

    if (still > 0) {
      final fading = Paint()..color = Colors.white.withValues(alpha: still);
      canvas
        ..drawPath(
          MarkOutlines.arch.place(rest.origin, rest.scale).path,
          fading,
        )
        ..drawPath(
          MarkOutlines.door.place(rest.origin, rest.scale).path,
          fading,
        );
    }

    final bridge = hollowArch(
      Rect.fromLTRB(
        size.width * _margin,
        size.height * _crown,
        size.width * (1 - _margin),
        size.height,
      ),
      size.width * _thickness,
    );

    if (swing < 1) {
      _half(canvas, size, bridge.path, white, left: true);
      _half(canvas, size, bridge.path, white, left: false);
    } else {
      // The crown gives a little; the feet stay planted.
      final met = bridge.map(
        (point) =>
            point +
            Offset(
              0,
              jolt * _joltBy * (1 - point.dy / size.height).clamp(0, 1),
            ),
      );
      canvas.drawPath(
        Outline.lerp(
          met,
          MarkOutlines.arch.place(rest.origin, rest.scale),
          close,
        ).path,
        white,
      );
    }

    if (pier > 0) {
      final floor = rest.project(Offset.zero & kManoWordmarkSize).bottom;
      canvas.drawPath(
        MarkOutlines.door
            .place(rest.origin, rest.scale)
            .map((point) => Offset(point.dx, floor + (point.dy - floor) * pier))
            .path,
        white,
      );
    }
  }

  void _half(
    Canvas canvas,
    Size size,
    Path bridge,
    Paint paint, {
    required bool left,
  }) {
    final hinge = Offset(left ? 0 : size.width, size.height);
    final middle = size.width / 2;
    canvas
      ..save()
      ..translate(hinge.dx, hinge.dy)
      ..rotate((1 - swing) * (left ? -_lowered : _lowered))
      ..translate(-hinge.dx, -hinge.dy)
      ..clipRect(
        left
            ? Rect.fromLTRB(0, 0, middle, size.height * 2)
            : Rect.fromLTRB(middle, 0, size.width, size.height * 2),
      )
      ..drawPath(bridge, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_BridgePainter old) =>
      old.flame != flame ||
      old.still != still ||
      old.swing != swing ||
      old.jolt != jolt ||
      old.close != close ||
      old.pier != pier ||
      old.open != open;
}
