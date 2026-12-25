import 'dart:math' as math;
import 'dart:ui';

import 'outline.dart';

/// One drop of a liquid that pulls on the others (a metaball).
typedef Drop = ({Offset centre, double radius});

/// What drop [index] looks like among [drops]; the union of all of them is the liquid.
Outline gooOutline(List<Drop> drops, int index) {
  final (:centre, :radius) = drops[index];
  final stride = radius * _stride;
  return [
    for (var i = 0; i < kOutlinePoints; i++)
      () {
        final ray = Offset.fromDirection(2 * math.pi * i / kOutlinePoints);
        var inside = radius;
        var outside = radius + stride;
        while (_pull(drops, centre + ray * outside) > 1) {
          inside = outside;
          outside += stride;
        }
        for (var n = 0; n < _refinements; n++) {
          final middle = (inside + outside) / 2;
          if (_pull(drops, centre + ray * middle) > 1) {
            inside = middle;
          } else {
            outside = middle;
          }
        }
        return centre + ray * outside;
      }(),
  ];
}

const double _stride = 0.15;
const int _refinements = 6;

/// The liquid is wherever this is over 1.
double _pull(List<Drop> drops, Offset at) {
  var pull = 0.0;
  for (final drop in drops) {
    pull +=
        drop.radius *
        drop.radius /
        math.max((at - drop.centre).distanceSquared, 1e-6);
  }
  return pull;
}
