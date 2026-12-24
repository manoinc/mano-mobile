import 'package:flutter/widgets.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_lockup.dart';

/// The finished word on a flame shutter, [lift] of the way open.
///
/// One piece going up, or, with a [descriptor], two parting between the lines.
class CortinaShutter extends StatelessWidget {
  const CortinaShutter({
    required this.letters,
    required this.lift,
    this.descriptor,
    this.descriptorArrival = 0,
    super.key,
  });

  final double letters;
  final double lift;
  final String? descriptor;
  final double descriptorArrival;

  @override
  Widget build(BuildContext context) {
    final face = RepaintBoundary(
      child: ManoDoorway(
        letters: letters,
        open: 0,
        descriptor: descriptor,
        descriptorArrival: descriptorArrival,
      ),
    );

    // Shut is one piece, so no hairline shows where it will part.
    if (lift <= 0) return face;
    if (descriptor == null) {
      return FractionalTranslation(translation: Offset(0, -lift), child: face);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        final seam = _seam(screen);

        return Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(
              offset: Offset(0, -seam * lift),
              child: ClipRect(clipper: _Band(0, seam), child: face),
            ),
            Transform.translate(
              offset: Offset(0, (screen.height - seam) * lift),
              child: ClipRect(clipper: _Band(seam, screen.height), child: face),
            ),
          ],
        );
      },
    );
  }

  /// Half way between the word and the line under it, so neither is cut.
  static double _seam(Size screen) =>
      ((screen.height + ManoLockup.openingHeightFor(screen.width)) / 2 +
              ManoSpacing.md / 2)
          .roundToDouble();
}

class _Band extends CustomClipper<Rect> {
  const _Band(this.top, this.bottom);

  final double top;
  final double bottom;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, top, size.width, bottom);

  @override
  bool shouldReclip(_Band old) => old.top != top || old.bottom != bottom;
}
