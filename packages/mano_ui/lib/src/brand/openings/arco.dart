import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import 'arco/opening_stage.dart';
import 'arco/opening_word.dart';
import 'arco/rising_arch.dart';

/// Splash direction "El arco que sube" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningArco extends StatelessWidget {
  const ManoOpeningArco({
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

  /// The arch that carries the app; the provider's follows another one.
  double _climb(OpeningClock clock) => ManoMotion.travel.transform(
    clock.opening(descriptor == null ? 0 : 60, 550),
  );

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 550),
    open: const Duration(milliseconds: 700),
    placeChild: (clock, child) => FractionalTranslation(
      translation: Offset(0, 1 - _climb(clock)),
      child: child,
    ),
    scene: (clock) => _ArchScene(
      letters: clock.arriving(150, 550),
      descriptor: descriptor,
      descriptorArrival: clock.arriving(390, 550),
      climb: _climb(clock),
      lead: descriptor == null
          ? null
          : ManoMotion.travel.transform(clock.opening(0, 490)),
      fade: clock.opening(550, 700),
    ),
    child: child,
  );
}

class _ArchScene extends StatelessWidget {
  const _ArchScene({
    required this.letters,
    required this.descriptor,
    required this.descriptorArrival,
    required this.climb,
    required this.lead,
    required this.fade,
  });

  final double letters;
  final String? descriptor;
  final double descriptorArrival;

  /// The app's arch, 0 to 1.
  final double climb;

  /// The arch running ahead of it, for the provider only.
  final double? lead;

  /// How far gone the word is, once the arch has passed.
  final double fade;

  Widget _word(Color color) => OpeningWord(
    color: color,
    letters: letters,
    descriptor: descriptor,
    descriptorArrival: descriptorArrival,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lead = this.lead;
    final front = lead ?? climb;

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(
          clipper: RisingArch(front, outside: true),
          child: ColoredBox(color: palette.flame, child: _word(Colors.white)),
        ),
        if (lead != null)
          ClipPath(
            clipper: RisingArch(lead),
            child: ClipPath(
              clipper: RisingArch(climb, outside: true),
              child: ColoredBox(color: palette.stone),
            ),
          ),
        if (front > 0)
          Opacity(
            opacity: 1 - fade,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipPath(
                  clipper: RisingArch(climb),
                  child: _PaperBehindWord(color: palette.paper),
                ),
                ClipPath(
                  clipper: RisingArch(front),
                  child: _word(palette.flame),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Paper down to just below the word, so the app never runs into the letters.
class _PaperBehindWord extends StatelessWidget {
  const _PaperBehindWord({required this.color});

  final Color color;

  /// How far below the word the paper is solid, and how long it takes to clear.
  static const double _solid = 72;
  static const double _clearing = 120;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final screen = constraints.biggest;
      if (screen.isEmpty) return const SizedBox.shrink();
      final solid = OpeningWord.boundsOn(screen).bottom + _solid;

      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color, color.withValues(alpha: 0)],
            stops: [
              0,
              (solid / screen.height).clamp(0, 1),
              ((solid + _clearing) / screen.height).clamp(0, 1),
            ],
          ),
        ),
      );
    },
  );
}
