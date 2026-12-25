import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../../openings/arco/opening_word.dart';

/// Cuts out the flourish under the signature, which swells into the whole screen.
class OutsideRubric extends CustomClipper<Path> {
  const OutsideRubric({
    required this.drawn,
    required this.swell,
    required this.belowDescriptor,
  });

  /// How much of the flourish is written, 0 to 1.
  final double drawn;

  /// How far it has grown, from a line to the screen, 0 to 1.
  final double swell;

  final bool belowDescriptor;

  /// How far under the word it is written, without and with a descriptor.
  static const double _gap = 30;
  static const double _descriptorGap = 72;

  /// Half the line's thickness, and how much it waves.
  static const double _thin = 3;
  static const double _wave = 7;

  /// An ellipse this many half-screens wide and tall covers the corners.
  static const double _cover = 1.5;

  static const int _steps = 48;

  @override
  Path getClip(Size size) {
    final screen = Path()..addRect(Offset.zero & size);
    if (size.isEmpty || drawn <= 0) return screen;
    final word = OpeningWord.boundsOn(size);

    final line = Offset(
      word.left + word.width * drawn / 2,
      word.bottom + (belowDescriptor ? _descriptorGap : _gap),
    );
    final centre = Offset.lerp(line, size.center(Offset.zero), swell)!;
    final wide = lerpDouble(
      word.width * drawn / 2,
      size.width / 2 * _cover,
      swell,
    )!;
    // Geometric, like the door camera, so it grows at a steady pace.
    final tall =
        _thin * math.pow(size.height / 2 * _cover / _thin, swell).toDouble();

    Offset edge(double u, double side) => Offset(
      centre.dx + u * wide,
      centre.dy +
          _wave * (1 - swell) * math.sin(u * math.pi) +
          side * tall * math.sqrt(math.max(0, 1 - u * u)),
    );

    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPolygon([
        for (var i = 0; i <= _steps; i++) edge(_at(i), -1),
        for (var i = _steps; i >= 0; i--) edge(_at(i), 1),
      ], true);
  }

  /// Steps packed towards the ends, where the ellipse turns fastest.
  static double _at(int step) => -math.cos(step / _steps * math.pi);

  @override
  bool shouldReclip(OutsideRubric old) =>
      old.drawn != drawn ||
      old.swell != swell ||
      old.belowDescriptor != belowDescriptor;
}
