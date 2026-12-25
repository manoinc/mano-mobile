import 'dart:math' as math;
import 'dart:ui';

import '../../mano_logo_paths.g.dart';

/// A hand as two outlines, body and thumb, that mix point for point with the `m`.
class HolaShape {
  const HolaShape({required this.body, required this.thumb});

  /// The mark: its arch is the body and its door the thumb.
  static final HolaShape m = HolaShape(body: _arch(), thumb: _door());

  static final HolaShape fist = HolaShape(
    body: _hand(
      width: 330,
      wrist: 200,
      knuckles: const [74, 66, 72, 96],
      fingers: 0,
    ),
    // Folded across the front, under the fingers.
    thumb: _capsule(
      const Offset(92, 214),
      const Offset(262, 196),
      40,
      fromRoot: true,
    ),
  );

  static final HolaShape palm = HolaShape(
    body: _hand(
      width: 310,
      wrist: 190,
      knuckles: const [66, 50, 58, 88],
      fingers: 1,
    ),
    thumb: _capsule(const Offset(110, 252), const Offset(-14, 84), 37),
  );

  final List<Offset> body;
  final List<Offset> thumb;

  /// The middle of the `m`, which every shape is drawn around.
  static const double _axis = 231.4;

  /// Points in each of the body's three stretches, and in the thumb.
  static const int _stretch = 72;

  static HolaShape lerp(HolaShape a, HolaShape b, double t) => HolaShape(
    body: _mix(a.body, b.body, t),
    thumb: _mix(a.thumb, b.thumb, t),
  );

  static List<Offset> _mix(List<Offset> a, List<Offset> b, double t) => [
    for (var i = 0; i < a.length; i++) Offset.lerp(a[i], b[i], t)!,
  ];

  /// Up the left leg, over a hump to the dip, over the other, and back along the feet.
  static List<Offset> _arch() {
    final metric = manoWordmarkM().computeMetrics().first;
    // Dense enough to land on the corners.
    final outline = _spread(metric.extractPath(0, metric.length), 1200);
    int nearest(Offset corner) {
      var best = 0;
      for (var i = 1; i < outline.length; i++) {
        if ((outline[i] - corner).distance <
            (outline[best] - corner).distance) {
          best = i;
        }
      }
      return best;
    }

    // The generated m winds the other way: over the humps from right to left.
    final ring = outline.reversed.toList();
    final left = ring.length - 1 - nearest(const Offset(0, 280));
    final dip = ring.length - 1 - nearest(const Offset(231, 41));
    final right = ring.length - 1 - nearest(const Offset(462, 280));
    List<Offset> between(int from, int until) => [
      for (var i = from; i != until; i = (i + 1) % ring.length) ring[i],
      ring[until],
    ];
    return [
      ..._even(between(left, dip)),
      ..._even(between(dip, right)),
      ..._even(between(right, left)),
    ];
  }

  /// The door, from its foot round to its foot, to match a thumb's capsule.
  static List<Offset> _door() {
    final metric = manoWordmarkDoor().computeMetrics().first;
    final ring = _spread(
      metric.extractPath(0, metric.length),
      400,
    ).reversed.toList();
    var start = 0;
    for (var i = 1; i < ring.length; i++) {
      final better =
          (ring[i] - const Offset(180, 280)).distance <
          (ring[start] - const Offset(180, 280)).distance;
      if (better) start = i;
    }
    return _even([...ring.skip(start), ...ring.take(start + 1)]);
  }

  /// Four fingers side by side on a palm; at [fingers] 0 they are only knuckles.
  static List<Offset> _hand({
    required double width,
    required double wrist,
    required List<double> knuckles,
    required double fingers,
  }) {
    // The palm's top, its foot, and the notch between two fingers.
    const top = 96.0;
    const foot = 330.0;
    final pitch = width / 4;
    final radius = pitch / 2 - 7 * fingers;
    final start = _axis - width / 2;

    List<Offset> finger(int i) {
      final x = start + pitch * (i + 0.5);
      // Straight fingers fan out a little from the palm.
      final lean = (i - 1.5) * 24 * fingers;
      final tip = top - 150 * fingers + (knuckles[i] - 66) * (0.7 + fingers);
      final cap = Offset(x + lean, tip);
      return [
        Offset(x - radius, top + 26),
        for (var a = 0; a <= 12; a++)
          cap + Offset.fromDirection(math.pi + a * math.pi / 12, radius),
        Offset(x + radius, top + 26),
      ];
    }

    final heel = [
      Offset(_axis - wrist / 2, foot),
      Offset(_axis - wrist / 2, 292),
      Offset(start + 14, 246),
      Offset(start, 206),
    ];
    final mirrored = [
      for (final p in heel.reversed) Offset(2 * _axis - p.dx, p.dy),
    ];
    return [
      ..._even([...heel, ...finger(0), ...finger(1)]),
      ..._even([
        ...finger(1).skip(14),
        ...finger(2),
        ...finger(3),
        ...mirrored,
      ]),
      ..._even([mirrored.last, heel.first]),
    ];
  }

  /// A thumb, started from whichever end keeps it from pinching on the way to the door.
  static List<Offset> _capsule(
    Offset root,
    Offset tip,
    double radius, {
    bool fromRoot = false,
  }) {
    final way = (tip - root).direction;
    List<Offset> end(Offset centre, double from) => [
      for (var a = 0; a <= 12; a++)
        centre + Offset.fromDirection(from + a * math.pi / 12, radius),
    ];
    final tipEnd = end(tip, way - math.pi / 2);
    final rootEnd = end(root, way + math.pi / 2);
    return _even(
      fromRoot
          ? [...rootEnd, ...tipEnd, rootEnd.first]
          : [rootEnd.last, ...tipEnd, ...rootEnd],
    );
  }

  static List<Offset> _even(List<Offset> line) =>
      _spread(Path()..addPolygon(line, false), _stretch);

  /// [count] points spaced evenly along [path], both ends included.
  static List<Offset> _spread(Path path, int count) {
    final metric = path.computeMetrics().first;
    return [
      for (var i = 0; i < count; i++)
        metric.getTangentForOffset(metric.length * i / (count - 1))!.position,
    ];
  }
}
