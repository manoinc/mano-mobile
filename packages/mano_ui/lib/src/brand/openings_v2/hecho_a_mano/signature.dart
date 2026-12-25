import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_word.dart';
import 'signature_path.dart';

/// `mano` signed with one pen stroke, whose ink then swells to fill the letters.
class Signature extends StatelessWidget {
  const Signature({
    required this.launched,
    required this.written,
    required this.filled,
    super.key,
  });

  /// How much of the launch frame's `m` is left, 0 to 1.
  final double launched;

  /// How much of the stroke is written, 0 to 1.
  final double written;

  /// How far the ink has spread, 0 to 1.
  final double filled;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SignaturePainter(launched, written, filled));
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.launched, this.written, this.filled);

  final double launched;
  final double written;
  final double filled;

  /// The pen, and the width at which its ink reaches even the `m`'s door.
  static const double _pen = 17;
  static const double _flooded = 380;

  static final _stroke = signaturePath().computeMetrics().single;
  static final Path _word = manoWordmark();

  /// A hand is steadier than [ManoMotion.travel], but still leans into it.
  static double _hand(double t) => (t + ManoMotion.travel.transform(t)) / 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (launched > 0) {
      _place(canvas, OpeningWord.boundsOn(size, letters: 0), () {
        canvas.drawPath(
          manoWordmarkM(),
          Paint()..color = Colors.white.withValues(alpha: launched),
        );
      });
    }
    if (written <= 0) return;

    _place(canvas, OpeningWord.boundsOn(size), () {
      if (filled >= 1) {
        canvas.drawPath(_word, Paint()..color = Colors.white);
        return;
      }
      final line = _stroke.extractPath(0, _stroke.length * _hand(written));
      final spread = ManoMotion.travel.transform(filled);
      canvas.drawPath(line, _ink(_pen, 1 - spread));
      if (filled > 0) {
        canvas
          ..clipPath(_word)
          ..drawPath(line, _ink(lerpDouble(_pen, _flooded, spread)!, 1));
      }
    });
  }

  static void _place(Canvas canvas, Rect word, VoidCallback draw) {
    canvas
      ..save()
      ..translate(word.left, word.top)
      ..scale(word.width / kManoWordmarkSize.width);
    draw();
    canvas.restore();
  }

  static Paint _ink(double width, double alpha) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = Colors.white.withValues(alpha: alpha);

  @override
  bool shouldRepaint(_SignaturePainter old) =>
      old.launched != launched ||
      old.written != written ||
      old.filled != filled;
}
