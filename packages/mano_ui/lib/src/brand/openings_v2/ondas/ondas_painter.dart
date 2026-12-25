import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';

/// The `m` on flame, knocking, inside rings of dots that spread from its door.
class OndasPainter extends CustomPainter {
  OndasPainter({
    required this.flame,
    required this.knock,
    required this.ripple,
    required this.clearing,
  });

  final Color flame;

  /// How far into a knock the door is, 0 to 1 and back.
  final double knock;

  /// How far the first wave has spread, 0 to 1; it only passes through.
  final double ripple;

  /// How far the second wave has spread, 0 to 1; it takes the flame with it.
  final double clearing;

  /// Logical pixels a knock moves the door.
  static const double _knockBy = 5;

  /// Between rings, and between the dots of one.
  static const double _gap = 22;

  /// How wide a wave is, from its front to its tail.
  static const double _band = 110;

  /// A crest's biggest dot.
  static const double _crest = 4;

  /// Big enough for neighbouring holes to meet, whatever way the rings line up.
  static const double _hole = 17;

  /// The first wave starts outside the `m`.
  static const double _clearOfMark = 72;

  static final Path _door = manoWordmarkDoor();
  static final Path _arch = Path.combine(
    PathOperation.difference,
    manoWordmarkM(),
    _door,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = Offset.zero & size;
    final camera = DoorCamera(screen: size, letters: 0, open: 0);
    final centre = camera.project(_door.getBounds()).center;
    final corner = Offset(
      math.max(centre.dx, size.width - centre.dx),
      math.max(centre.dy, size.height - centre.dy),
    ).distance;
    final reach = corner + _band + _gap;
    final cleared = clearing * reach;

    canvas.clipRect(screen);
    // Its own layer only while there are holes to punch in it.
    if (clearing > 0) canvas.saveLayer(screen, Paint());
    canvas.drawRect(screen, Paint()..color = flame);
    _mark(canvas, camera);

    if (clearing > 0) {
      final clear = Paint()..blendMode = BlendMode.clear;
      // One ring further back, so the plain circle behind never leaves a rim.
      _rings(canvas, centre, from: cleared - _band - _gap, until: cleared, (
        radius,
      ) {
        final grown = ((cleared - radius) / _band).clamp(0.0, 1.0);
        return clear..strokeWidth = 2 * _hole * grown;
      });
      if (cleared > _band) canvas.drawCircle(centre, cleared - _band, clear);
      // White dots run just ahead of the holes, as the first wave's did.
      _wave(canvas, centre, front: cleared + _band, reach: reach);
      canvas.restore();
    }
    if (ripple > 0 && ripple < 1) {
      _wave(canvas, centre, front: _clearOfMark + ripple * reach, reach: reach);
    }
  }

  void _mark(Canvas canvas, DoorCamera camera) {
    final white = Paint()..color = Colors.white;
    canvas
      ..save()
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.scale)
      ..drawPath(_arch, white)
      ..translate(0, -knock * _knockBy / camera.scale)
      ..drawPath(_door, white)
      ..restore();
  }

  /// White dots that swell and shrink again as the wave passes under them.
  void _wave(
    Canvas canvas,
    Offset centre, {
    required double front,
    required double reach,
  }) {
    final paint = Paint();
    _rings(
      canvas,
      centre,
      from: math.max(_clearOfMark, front - _band),
      until: front,
      (radius) {
        final swell = math.sin(math.pi * (front - radius) / _band);
        final faded = 1 - 0.6 * (radius / reach).clamp(0.0, 1.0);
        return paint
          ..color = Colors.white.withValues(alpha: faded * swell.clamp(0, 1))
          ..strokeWidth = 2 * _crest * swell.clamp(0, 1);
      },
    );
  }

  /// Every ring in the window, drawn with the paint its radius asks for.
  static void _rings(
    Canvas canvas,
    Offset centre,
    Paint Function(double radius) paintAt, {
    required double from,
    required double until,
  }) {
    for (
      var ring = math.max(0, (from / _gap).ceil());
      ring * _gap < until;
      ring++
    ) {
      final radius = ring * _gap;
      final dots = math.max(1, (2 * math.pi * radius / _gap).ceil());
      final points = Float32List(dots * 2);
      for (var i = 0; i < dots; i++) {
        // Half a step on every other ring, so no spokes line up.
        final angle = 2 * math.pi * (i + (ring.isOdd ? 0.5 : 0)) / dots;
        points[i * 2] = centre.dx + radius * math.cos(angle);
        points[i * 2 + 1] = centre.dy + radius * math.sin(angle);
      }
      canvas.drawRawPoints(
        PointMode.points,
        points,
        paintAt(radius)..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(OndasPainter old) =>
      old.flame != flame ||
      old.knock != knock ||
      old.ripple != ripple ||
      old.clearing != clearing;
}
