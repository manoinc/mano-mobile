import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart' show Colors;

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';
import '../punto_m/outline.dart';

const Color _paper = Colors.white;

/// The sheet once unfolded: exactly around the `m`.
final Rect _sheet = Rect.fromLTRB(
  0,
  0,
  kManoWordmarkGlyphExtents.first.$2,
  kManoWordmarkSize.height,
);

/// The square it starts as.
final Rect _square = Rect.fromCenter(
  center: kMarkCentre,
  width: _sheet.height,
  height: _sheet.height,
);

final Path _whole = manoWordmarkM();
final Outline _squared = alignedTo(
  MarkOutlines.arch,
  resample(Path()..addRect(_square)),
);

/// The `m` closing into a square, folding, opening into a sheet, and losing its spare paper.
void paintFolds(Canvas canvas, OpeningClock clock) {
  // Held closer while it is folded, so the planes can be read.
  final near =
      1 +
      _closer *
          (ManoMotion.travel.transform(clock.arriving(20, 200)) -
              ManoMotion.travel.transform(clock.arriving(640, 880)));
  canvas
    ..save()
    ..translate(kMarkCentre.dx, kMarkCentre.dy)
    ..scale(near)
    ..translate(-kMarkCentre.dx, -kMarkCentre.dy);
  _paintSheet(canvas, clock);
  canvas.restore();
}

void _paintSheet(Canvas canvas, OpeningClock clock) {
  final white = Paint()..color = _paper;
  final close = ManoMotion.travel.transform(clock.arriving(20, 180));
  final trim = clock.arriving(640, 860);

  if (close < 1) {
    if (close <= 0) {
      canvas.drawPath(_whole, white);
    } else {
      canvas
        ..drawPath(
          outlinePath(lerpOutline(MarkOutlines.arch, _squared, close)),
          white,
        )
        ..drawPath(outlinePath(MarkOutlines.door), white);
    }
  } else if (trim <= 0) {
    _unfoldSides(canvas, clock.arriving(500, 660));
    _foldCorners(canvas, clock);
  } else {
    _trimToMark(canvas, clock);
  }
}

/// All four corners to the middle and back, one after another.
void _foldCorners(Canvas canvas, OpeningClock clock) {
  final corners = [
    _square.topLeft,
    _square.topRight,
    _square.bottomRight,
    _square.bottomLeft,
  ];
  canvas.drawPath(
    Path()..addPolygon([
      for (var i = 0; i < 4; i++) (corners[i] + corners[(i + 1) % 4]) / 2,
    ], true),
    Paint()..color = _paper,
  );
  for (var i = 0; i < 4; i++) {
    final corner = corners[i];
    final fold =
        ManoMotion.travel.transform(
          clock.arriving(180 + i * 30, 330 + i * 30),
        ) -
        ManoMotion.travel.transform(clock.arriving(420 + i * 20, 560 + i * 20));
    _flap(
      canvas,
      [
        corner,
        (corner + corners[(i + 1) % 4]) / 2,
        (corner + corners[(i + 3) % 4]) / 2,
      ],
      hinge: ((corner + _square.center) / 2, _square.center - corner),
      turn: fold,
      plane: const [.02, .07, .14, .09][i],
    );
  }
}

/// The two side panels swinging out from behind the square.
void _unfoldSides(Canvas canvas, double t) {
  if (t <= 0) return;
  final out = ManoMotion.travel.transform(t);
  for (final (hinge, edge) in [
    (_square.left, _sheet.left),
    (_square.right, _sheet.right),
  ]) {
    _flap(
      canvas,
      [
        Offset(hinge, _sheet.top),
        Offset(edge, _sheet.top),
        Offset(edge, _sheet.bottom),
        Offset(hinge, _sheet.bottom),
      ],
      hinge: (Offset(hinge, 0), const Offset(1, 0)),
      turn: 1 - out,
    );
  }
}

/// Corners, notch and the gaps between the legs turning under the `m`.
void _trimToMark(Canvas canvas, OpeningClock clock) {
  final Rect(:right, :bottom) = _sheet;
  double turn(int from) =>
      ManoMotion.travel.transform(clock.arriving(from, from + 160)) / 2;

  // Half a turn is enough: from there each flap is hidden behind the paper.
  _flap(
    canvas,
    [Offset.zero, const Offset(88, 0), const Offset(0, 88)],
    hinge: (const Offset(44, 44), const Offset(1, 1)),
    turn: turn(640),
  );
  _flap(
    canvas,
    [Offset(right, 0), Offset(right - 88, 0), Offset(right, 88)],
    hinge: (Offset(right - 44, 44), const Offset(-1, 1)),
    turn: turn(660),
  );
  _flap(
    canvas,
    [
      const Offset(80, 0),
      Offset(right - 80, 0),
      Offset(right - 80, 44),
      const Offset(80, 44),
    ],
    hinge: (const Offset(0, 44), const Offset(0, 1)),
    turn: turn(680),
  );
  _flap(
    canvas,
    [
      const Offset(100, 104),
      Offset(right - 100, 104),
      Offset(right - 100, bottom),
      Offset(100, bottom),
    ],
    hinge: (const Offset(0, 104), const Offset(0, 1)),
    turn: turn(700),
  );

  canvas.drawPath(_whole, Paint()..color = _paper);
  _creases(canvas, clock.arriving(640, 760) * (1 - clock.arriving(820, 960)));
}

/// The planes the folds leave on the `m`, flattening out as [depth] goes.
void _creases(Canvas canvas, double depth) {
  if (depth <= 0) return;
  final middle = kMarkCentre.dx;
  final Rect(:right, :bottom) = _sheet;
  final planes = [
    (
      [
        Offset.zero,
        const Offset(106, 0),
        const Offset(106, 110),
        Offset(0, bottom),
      ],
      .05,
    ),
    ([Offset(0, bottom), const Offset(106, 110), Offset(106, bottom)], .16),
    (
      [
        const Offset(106, 0),
        Offset(middle, 41),
        Offset(middle, 147),
        const Offset(106, 110),
      ],
      .22,
    ),
    (
      [
        Offset(middle, 41),
        Offset(right - 106, 0),
        Offset(right - 106, 110),
        Offset(middle, 147),
      ],
      .08,
    ),
    (
      [
        Offset(right - 106, 0),
        Offset(right, 0),
        Offset(right, bottom),
        Offset(right - 106, 110),
      ],
      .18,
    ),
    (
      [const Offset(178, 180), const Offset(284, 180), Offset(178, bottom)],
      .12,
    ),
  ];
  canvas
    ..save()
    ..clipPath(_whole);
  for (final (points, shade) in planes) {
    canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = ManoPalette.light.ink.withValues(alpha: shade * depth),
    );
  }
  canvas.restore();
}

/// One panel turning about [hinge], a point and a normal; [turn] 1 is folded over, shaded by [plane].
void _flap(
  Canvas canvas,
  List<Offset> points, {
  required (Offset, Offset) hinge,
  required double turn,
  double plane = 0,
}) {
  final angle = turn * math.pi;
  final (on, normal) = hinge;
  final unit = normal / normal.distance;
  final lift = math.sin(angle);

  final turned = [
    for (final point in points)
      () {
        final Offset(:dx, :dy) = point - on;
        final away = dx * unit.dx + dy * unit.dy;
        final flat = point - unit * away;
        // Nearer the eye is a little bigger and higher: perspective, faked.
        return flat +
            unit * (away * math.cos(angle)) -
            Offset(0, away.abs() * lift * _raise);
      }(),
  ];
  final side = turn > .5 ? ManoPalette.light.stone : _paper;
  canvas.drawPath(
    Path()..addPolygon(turned, true),
    Paint()
      ..color = Color.lerp(
        side,
        ManoPalette.light.ink,
        lift * _shadow + (turn > .5 ? plane : 0),
      )!,
  );
}

const double _raise = .22;
const double _shadow = .4;

/// How much bigger the sheet is while it is being folded.
const double _closer = .5;
