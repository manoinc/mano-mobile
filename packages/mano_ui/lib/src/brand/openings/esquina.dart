import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../mano_lockup.dart';
import '../mano_logo_paths.g.dart';
import 'arco/opening_stage.dart';
import 'arco/opening_word.dart';

/// Splash direction "De la esquina" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningEsquina extends StatelessWidget {
  const ManoOpeningEsquina({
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

  /// Read out, but not drawn: this film is the same in both apps.
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 715),
    open: const Duration(milliseconds: 435),
    scene: (clock) => _CornerScene(
      drain: ManoMotion.travel.transform(clock.arriving(0, 230)),
      letters: clock.arriving(230, 715),
      travel: ManoMotion.travel.transform(clock.opening(0, 400)),
      reveal: clock.opening(120, 400),
      // Gone once landed: the welcome screen has its own, the others none.
      wordFade: clock.opening(360, 435),
    ),
    child: child,
  );
}

class _CornerScene extends StatelessWidget {
  const _CornerScene({
    required this.drain,
    required this.letters,
    required this.travel,
    required this.reveal,
    required this.wordFade,
  });

  /// How much of the flame ground has gone into the `m`.
  final double drain;
  final double letters;

  /// How far the word is on its way to the corner.
  final double travel;

  /// How much of the app shows through the page.
  final double reveal;
  final double wordFade;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The bar's end of the screen is flame until the drain is well under way.
      value: statusBarOver(
        drain < 0.5 ? Brightness.dark : Theme.of(context).brightness,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 1 - reveal,
            child: ColoredBox(color: palette.paper),
          ),
          Opacity(
            opacity: 1 - wordFade,
            child: _ToCorner(
              travel: travel,
              letters: letters,
              child: OpeningWord(color: palette.flame, letters: letters),
            ),
          ),
          if (drain < 1)
            Opacity(
              opacity: 1 - reveal,
              child: ClipPath(
                clipper: _Drain(drain),
                child: ColoredBox(
                  color: palette.flame,
                  child: OpeningWord(color: Colors.white, letters: letters),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carries the centred word to where every first screen draws its own.
class _ToCorner extends StatelessWidget {
  const _ToCorner({
    required this.travel,
    required this.letters,
    required this.child,
  });

  final double travel;
  final double letters;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final safeArea = MediaQuery.paddingOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final from = OpeningWord.boundsOn(
          constraints.biggest,
          letters: letters,
        );
        if (from.isEmpty) return child;

        final to =
            Offset(
              safeArea.left + ManoLockup.inset,
              safeArea.top + ManoLockup.inset,
            ) &
            Size(
              ManoLockup.restingHeight * kManoWordmarkSize.aspectRatio,
              ManoLockup.restingHeight,
            );
        final now = Rect.lerp(from, to, travel)!;
        final scale = now.width / from.width;
        final shift = now.topLeft - from.topLeft * scale;

        return Transform(
          transform: Matrix4.translationValues(shift.dx, shift.dy, 0)
            ..scaleByDouble(scale, scale, 1, 1),
          child: child,
        );
      },
    );
  }
}

/// A circle closing on the middle of the screen, where the `m` is.
class _Drain extends CustomClipper<Path> {
  const _Drain(this.drain);

  final double drain;

  @override
  Path getClip(Size size) => Path()
    ..addOval(
      Rect.fromCircle(
        center: size.center(Offset.zero),
        radius: size.bottomRight(Offset.zero).distance / 2 * (1 - drain),
      ),
    );

  @override
  bool shouldReclip(_Drain old) => old.drain != drain;
}
