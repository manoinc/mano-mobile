import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../mano_wordmark.dart';

/// The word in one colour, exactly where La puerta spells it: the native
/// still's `m` at [letters] 0, the centred word at 1.
class OpeningWord extends StatelessWidget {
  const OpeningWord({
    required this.color,
    this.letters = 0,
    this.descriptor,
    this.descriptorArrival = 0,
    super.key,
  });

  final Color color;

  /// How much of the word has arrived, 0 to 1.
  final double letters;

  /// A second line under the word, such as "Profesionales".
  final String? descriptor;

  /// How far through arriving [descriptor] is, 0 to 1.
  final double descriptorArrival;

  /// How far below its place the descriptor starts.
  static const double _descriptorRise = 8;

  /// Where the word sits on [screen].
  static Rect boundsOn(Size screen, {double letters = 1}) => DoorCamera(
    screen: screen,
    letters: letters,
    open: 0,
  ).project(Offset.zero & kManoWordmarkSize);

  @override
  Widget build(BuildContext context) {
    final descriptor = this.descriptor;
    final arrival = ManoMotion.entrance.transform(descriptorArrival);

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _WordPainter(letters: letters, color: color),
            ),
          ),
          if (descriptor != null && !constraints.biggest.isEmpty)
            Positioned(
              left: 0,
              right: 0,
              top:
                  boundsOn(constraints.biggest, letters: letters).bottom +
                  ManoSpacing.md +
                  (1 - arrival) * _descriptorRise,
              child: Opacity(
                opacity: arrival,
                child: Text(
                  descriptor,
                  textAlign: TextAlign.center,
                  // Part of the lockup, so it scales with the logo, not the text setting.
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: color),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WordPainter extends CustomPainter {
  _WordPainter({required this.letters, required this.color});

  final double letters;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final word = OpeningWord.boundsOn(size, letters: letters);

    canvas
      ..save()
      ..translate(word.left, word.top)
      ..scale(word.width / kManoWordmarkSize.width);
    for (var i = 0; i < kManoWordmarkGlyphs.length; i++) {
      ManoWordmark.paintGlyph(
        canvas,
        i,
        ManoWordmark.glyphProgress(i, letters),
        color,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WordPainter old) =>
      old.letters != letters || old.color != color;
}
