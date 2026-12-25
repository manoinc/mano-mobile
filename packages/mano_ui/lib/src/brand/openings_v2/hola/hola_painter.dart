import 'package:flutter/material.dart';

import '../../mano_doorway.dart';
import 'hola_shapes.dart';

/// A white hand on flame that starts and ends as the `m`.
class HolaPainter extends CustomPainter {
  HolaPainter({
    required this.flame,
    required this.fist,
    required this.knock,
    required this.palm,
    required this.wave,
    required this.home,
  });

  final Color flame;

  /// How far the `m` has closed into a fist, 0 to 1.
  final double fist;

  /// How far into a knock, 0 to 1 and back.
  final double knock;

  /// How far the fist has opened into a palm, 0 to 1.
  final double palm;

  /// Which way the palm leans, -1 to 1.
  final double wave;

  /// How far the hand has turned back into the `m`, 0 to 1.
  final double home;

  /// How far it leans when it waves, in radians.
  static const double _lean = 0.2;

  /// How much bigger than the `m` the hand is, so a wave reads from afar.
  static const double _bigger = 0.7;

  /// The wrist it swings from, in wordmark units.
  static const Offset _wrist = Offset(231.4, 340);

  /// What it grows around.
  static const Offset _palm = Offset(231.4, 200);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final camera = DoorCamera(screen: size, letters: 0, open: 0);
    final shape = HolaShape.lerp(
      HolaShape.lerp(
        HolaShape.lerp(HolaShape.m, HolaShape.fist, fist),
        HolaShape.palm,
        palm,
      ),
      HolaShape.m,
      home,
    );

    final hand = fist * (1 - home);
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = flame)
      ..save()
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.scale)
      ..translate(_palm.dx, _palm.dy)
      ..scale(1 + _bigger * hand)
      ..translate(-_palm.dx, -_palm.dy)
      ..translate(_wrist.dx, _wrist.dy)
      ..rotate(wave * _lean * (1 - home))
      // A knock comes at the glass, so it grows and dips.
      ..scale(1 + 0.16 * knock)
      ..translate(-_wrist.dx, -_wrist.dy + 26 * knock);

    final white = Paint()..color = Colors.white;
    final line = Paint()
      ..color = flame
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 13 * hand;
    final thumb = Path()..addPolygon(shape.thumb, true);
    canvas.drawPath(Path()..addPolygon(shape.body, true), white);
    if (hand > 0) {
      // The curled fingers' edges, which the opening palm takes away.
      final curled = hand * (1 - palm);
      if (curled > 0) {
        for (var i = 1; i < 4; i++) {
          final x = _wrist.dx + (i - 2) * 82.5;
          canvas.drawLine(
            Offset(x, 112),
            Offset(x, 112 + 60 * curled),
            Paint()
              ..color = flame
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 11 * curled,
          );
        }
      }
      canvas.drawPath(thumb, line);
    }
    canvas
      ..drawPath(thumb, white)
      ..restore();
  }

  @override
  bool shouldRepaint(HolaPainter old) =>
      old.flame != flame ||
      old.fist != fist ||
      old.knock != knock ||
      old.palm != palm ||
      old.wave != wave ||
      old.home != home;
}
