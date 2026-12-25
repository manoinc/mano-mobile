import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../cuadra/door_zoom.dart';
import 'roller_route.dart';

/// The flame still to be painted over, with the `m` on its last stripe.
class FlameStripesPainter extends CustomPainter {
  FlameStripesPainter({required this.route, required this.flame});

  final RollerRoute route;
  final Color flame;

  static final Path _m = manoWordmarkM();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    // Hard edges, so touching stripes show no hairline of the app.
    final paint = Paint()
      ..color = flame
      ..isAntiAlias = false;
    if (route.rolled <= 0) {
      canvas.drawRect(Offset.zero & size, paint);
    } else {
      for (final stripe in route.unpainted) {
        if (!stripe.isEmpty) canvas.drawRect(stripe, paint);
      }
    }

    canvas
      ..save()
      ..clipRect(route.unpainted.last)
      ..translate(size.width / 2, size.height / 2)
      ..scale(DoorZoom.launchScale)
      ..translate(-DoorZoom.middle.dx, -DoorZoom.middle.dy)
      ..drawPath(_m, Paint()..color = Colors.white)
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(FlameStripesPainter old) =>
      old.route != route || old.flame != flame;
}

/// The roller itself, handle down.
class RollerPainter extends CustomPainter {
  RollerPainter({required this.route, required this.palette});

  final RollerRoute route;
  final ManoPalette palette;

  /// How many pixels of rolling turn the sleeve once.
  static const double _turn = RollerRoute.sleeveHeight * math.pi;
  static const int _seams = 4;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || route.entered <= 0) return;
    canvas.clipRect(Offset.zero & size);
    final axle = route.axle;
    final half = route.sleeveWidth / 2;
    const tall = RollerRoute.sleeveHeight;
    final sleeve = Rect.fromCenter(
      center: Offset.zero,
      width: route.sleeveWidth,
      height: tall,
    );
    // On the screen's side of the sleeve, so the wire is always in view.
    final side = axle.dx > route.screen.width / 2 + 1 ? -1.0 : 1.0;

    final wire = Paint()
      ..color = palette.faint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas
      ..save()
      ..translate(axle.dx, axle.dy)
      ..rotate(route.swing)
      ..drawPath(
        Path()
          ..moveTo(side * half, 0)
          ..lineTo(side * (half + 12), 0)
          ..lineTo(side * (half + 12), 58)
          ..lineTo(side * half * 0.5, 74)
          ..lineTo(side * half * 0.5, 112),
        wire,
      )
      ..drawRRect(
        RRect.fromLTRBR(
          side * half * 0.5 - 10,
          106,
          side * half * 0.5 + 10,
          RollerRoute.reach - 6,
          const Radius.circular(10),
        ),
        Paint()..color = palette.ink,
      );

    // The sleeve, loaded with the app's own paper.
    final shape = RRect.fromRectAndRadius(
      sleeve,
      const Radius.circular(ManoRadius.sm),
    );
    canvas
      ..clipRRect(shape)
      ..drawRect(sleeve, Paint()..color = palette.sand)
      ..drawRect(
        Rect.fromLTRB(-half, tall * 0.2, half, tall / 2),
        Paint()..color = palette.stone,
      );
    // Seams in the nap run over the sleeve as it turns.
    final angle = axle.dy / _turn * 2 * math.pi;
    for (var i = 0; i < _seams; i++) {
      final around = (angle + i * 2 * math.pi / _seams) % (2 * math.pi);
      if (around > math.pi) continue;
      final y = -math.cos(around) * tall / 2;
      canvas.drawRect(
        Rect.fromLTRB(-half, y - 1.5, half, y + 1.5),
        Paint()
          ..color = palette.faint.withValues(alpha: 0.45 * math.sin(around)),
      );
    }
    canvas
      ..drawRect(
        Rect.fromLTRB(-half, -tall / 2, -half + 7, tall / 2),
        Paint()..color = palette.clay,
      )
      ..drawRect(
        Rect.fromLTRB(half - 7, -tall / 2, half, tall / 2),
        Paint()..color = palette.clay,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(RollerPainter old) =>
      old.route != route || old.palette != palette;
}
