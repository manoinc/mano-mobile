import 'package:flutter/widgets.dart';

import '../../mano_logo_paths.g.dart';

/// Clips to an arch climbing from the bottom edge until it covers the screen:
/// one shoulder of the `m`, as wide as the screen, with no end to its legs.
class RisingArch extends CustomClipper<Path> {
  const RisingArch(this.climb, {this.outside = false});

  /// 0 has it just below the screen, 1 has it covering everything.
  final double climb;

  /// Clips to what the arch has not reached yet instead.
  final bool outside;

  // The left shoulder, in wordmark units; past 208 the `m` dips.
  static const double _left = 4;
  static const double _right = 208;

  /// Down here the `m` is solid from side to side.
  static const double _springing = 95;

  /// Longer than any screen is tall, once scaled.
  static const double _legs = 3000;

  static final Path _shape = Path.combine(
    PathOperation.union,
    manoWordmarkM(),
    Path()..addRect(
      Rect.fromLTRB(0.4, _springing, kManoWordmarkGlyphExtents.first.$2, _legs),
    ),
  );

  @override
  Path getClip(Size size) {
    if (size.isEmpty) return Path();
    final scale = size.width / (_right - _left);
    final crown = size.height - climb * (size.height + _springing * scale);

    final arch = _shape.transform(
      (Matrix4.translationValues(
        -_left * scale,
        crown,
        0,
      )..scaleByDouble(scale, scale, 1, 1)).storage,
    );
    if (!outside) return arch;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(arch, Offset.zero);
  }

  @override
  bool shouldReclip(RisingArch old) =>
      old.climb != climb || old.outside != outside;
}
