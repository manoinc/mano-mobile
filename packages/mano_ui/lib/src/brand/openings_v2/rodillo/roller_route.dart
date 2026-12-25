import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';

/// Where the roller is, and how much of each stripe it has painted.
///
/// Up the left side, over the top, down the right side, back under, and up the
/// middle for the last stripe: the one with the `m` on it.
@immutable
class RollerRoute {
  const RollerRoute({
    required this.screen,
    required this.entered,
    required this.dipped,
    required this.rolled,
  });

  final Size screen;

  /// How far it has come up from under the screen to wait, 0 to 1.
  final double entered;

  /// How far it has ducked back down, loading paint for the first stripe, 0 to 1.
  final double dipped;

  /// How far along the route it is, 0 to 1.
  final double rolled;

  /// The middle stripe, wide enough for the `m` and "Profesionales".
  static const double _middleShare = 0.44;

  static const double sleeveHeight = 54;

  /// From the axle to the end of the handle.
  static const double reach = 210;

  /// How far past an edge the axle goes before it turns.
  static const double _past = 40;

  /// How high up the screen it waits.
  static const double _waitsAt = 128;

  double get sleeveWidth => screen.width * _middleShare;

  /// The middle stripe's sides, on whole pixels so stripes meet cleanly.
  double get middleLeft => ((screen.width - sleeveWidth) / 2).floorToDouble();
  double get middleRight => screen.width - middleLeft;

  double get _under => screen.height + _past;

  /// The lengths of the five legs: left, over, right, under, middle.
  List<double> get _legs => [
    screen.height + 2 * _past,
    screen.width * 0.7,
    screen.height + 2 * _past,
    screen.width * 0.35,
    // On until the handle has left too.
    screen.height + _past + reach,
  ];

  /// How far along each leg it is, 0 to 1.
  List<double> get legs {
    final lengths = _legs;
    final total = lengths.reduce((a, b) => a + b);
    var left = Curves.easeInOutSine.transform(rolled) * total;
    return [
      for (final length in lengths)
        () {
          final done = (left / length).clamp(0.0, 1.0);
          left -= length;
          return done;
        }(),
    ];
  }

  double get _leftX => middleLeft - sleeveWidth / 2;
  double get _rightX => middleRight + sleeveWidth / 2;

  /// The middle of the sleeve on screen.
  Offset get axle {
    if (rolled <= 0) {
      final waiting = _under + (-_past - _waitsAt) * entered;
      return Offset(_leftX, waiting + (_under - waiting) * dipped);
    }
    final [up, over, down, under, last] = legs;
    if (last > 0) {
      return Offset(screen.width / 2, _under - last * (_under + reach));
    }
    if (under > 0) {
      return Offset(_rightX + (screen.width / 2 - _rightX) * under, _under);
    }
    if (down > 0) return Offset(_rightX, -_past + down * (_under + _past));
    if (over > 0) return Offset(_leftX + (_rightX - _leftX) * over, -_past);
    return Offset(_leftX, _under - up * (_under + _past));
  }

  /// How far the handle swings behind on the way over the top, in radians.
  double get swing {
    final over = legs[1];
    return over <= 0 || over >= 1
        ? 0
        : 0.5 * ManoMotion.travel.transform(1 - (2 * over - 1).abs());
  }

  /// What is still flame: the left, right and middle stripes.
  List<Rect> get unpainted {
    final [up, _, down, _, last] = legs;
    final height = screen.height;
    double upTo(double leg, double end) =>
        (_under - leg * (_under + end)).clamp(0, height).toDouble();
    return [
      Rect.fromLTRB(0, 0, middleLeft, upTo(up, _past)),
      Rect.fromLTRB(
        middleRight,
        (-_past + down * (_under + _past)).clamp(0, height).toDouble(),
        screen.width,
        height,
      ),
      Rect.fromLTRB(middleLeft, 0, middleRight, upTo(last, reach)),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is RollerRoute &&
      other.screen == screen &&
      other.entered == entered &&
      other.dipped == dipped &&
      other.rolled == rolled;

  @override
  int get hashCode => Object.hash(screen, entered, dipped, rolled);
}
