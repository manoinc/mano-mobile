import 'dart:ui';

/// The pen's way through `mano` in one go, in wordmark coordinates.
Path signaturePath() => Path()
  // The m: up its first leg and over both shoulders.
  ..moveTo(53, 262)
  ..lineTo(53, 120)
  ..cubicTo(53, 40, 118, 40, 160, 72)
  ..cubicTo(205, 104, 262, 104, 306, 72)
  ..cubicTo(350, 40, 410, 50, 410, 120)
  ..lineTo(410, 230)
  // Up into the a: round its bowl, then down its stem.
  ..cubicTo(410, 300, 500, 262, 560, 110)
  ..cubicTo(600, 20, 728, 30, 728, 140)
  ..cubicTo(728, 256, 540, 262, 540, 140)
  ..cubicTo(540, 20, 728, 20, 728, 130)
  ..lineTo(728, 230)
  // The n: up, down its stem, and over its shoulder.
  ..cubicTo(728, 300, 859, 180, 859, 60)
  ..lineTo(859, 250)
  ..lineTo(859, 150)
  ..cubicTo(859, 14, 1043, 14, 1043, 140)
  ..lineTo(1043, 225)
  // The o, once around.
  ..cubicTo(1043, 300, 1175, 250, 1175, 140)
  ..cubicTo(1175, 16, 1355, 16, 1355, 140)
  ..cubicTo(1355, 264, 1175, 264, 1175, 140);
