import 'dart:math' as math;

import '../theme/mano_theme.dart';
import 'mano_logo_paths.g.dart';

/// The wordmark's sizes: in a screen's top-left corner, and while opening.
abstract final class ManoLockup {
  /// The wordmark's height at rest, in a screen's top-left corner.
  static const double restingHeight = 30;

  /// Its inset from the leading and top edges of the safe area.
  static const double inset = ManoSpacing.lg;

  /// The `m`'s height in the phone's own launch screen, and so in our first frame.
  static const double preferredOpeningHeight = 64;

  /// The opening height at which the whole word still fits [availableWidth].
  ///
  /// Never negative: Flutter's first frame can arrive before the surface has a size.
  static double openingHeightFor(double availableWidth) => math.max(
    0,
    math.min(
      preferredOpeningHeight,
      (availableWidth - 2 * inset) / kManoWordmarkSize.aspectRatio,
    ),
  );
}
