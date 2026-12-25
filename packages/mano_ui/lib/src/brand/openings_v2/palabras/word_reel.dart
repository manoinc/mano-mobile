import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../openings/arco/opening_word.dart';

/// A reel on flame that rolls from the `m`, through the trades, to the word.
class WordReel extends StatelessWidget {
  const WordReel({
    required this.position,
    required this.descriptor,
    required this.descriptorArrival,
    super.key,
  });

  /// Which item is centred: 0 is the `m`, then one per trade, then the word.
  final double position;

  final String? descriptor;
  final double descriptorArrival;

  static const List<String> trades = [
    'plomero',
    'electricista',
    'pintora',
    'cerrajero',
    'aseo',
  ];

  /// When the reel starts, how long each trade gets, and the last, slower roll.
  static const double _start = 60;
  static const double _flick = 130;
  static const double _landing = 290;

  /// The gap between two items, centre to centre.
  static const double _pitch = 76;

  /// Where the reel is [ms] in; each roll snaps, then rests so it can be read.
  static double positionAt(double ms) {
    final rolled = (ms - _start) / _flick;
    if (rolled <= 0) return 0;
    if (rolled < trades.length) {
      return rolled.floor() + ManoMotion.entrance.transform(rolled % 1);
    }
    final landing = (ms - _start - trades.length * _flick) / _landing;
    return trades.length + ManoMotion.entrance.transform(landing.clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.palette.flame,
    child: Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i <= trades.length + 1; i++)
          if ((i - position).abs() < 1)
            Transform.translate(
              offset: Offset(0, (i - position) * _pitch),
              child: Opacity(
                opacity: 1 - (i - position).abs(),
                child: _item(context, i),
              ),
            ),
      ],
    ),
  );

  Widget _item(BuildContext context, int index) {
    if (index == 0) return const OpeningWord(color: Colors.white);
    if (index > trades.length) {
      return OpeningWord(
        color: Colors.white,
        letters: 1,
        descriptor: descriptor,
        descriptorArrival: descriptorArrival,
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ManoSpacing.lg),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            trades[index - 1],
            // Part of the lockup, so it scales with the logo, not the text setting.
            textScaler: TextScaler.noScaling,
            style: Theme.of(context).textTheme.displayLarge
                ?.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
