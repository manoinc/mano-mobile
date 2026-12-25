import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../mano_logo_paths.g.dart';
import '../punto_m/outline.dart';

/// The `m`, roller, wrench, drop, plug and the `m` again.
const int kTradeChanges = 5;

/// Two pieces each, like the `m`: the lower one always ends up as the door.
typedef _Trade = ({Outline body, Outline foot});

final Path _whole = manoWordmarkM();

final List<_Trade> _trades = () {
  final mark = (body: MarkOutlines.arch, foot: MarkOutlines.door);
  final trades = [mark];
  for (final (body, foot) in [_roller(), _wrench(), _drop(), _plug()]) {
    trades.add(
      _after(trades.last, _bigger(resample(body)), _bigger(resample(foot))),
    );
  }
  return [...trades, _after(trades.last, mark.body, mark.foot)];
}();

/// The tools are finer than the `m`, so they are drawn a little bigger.
Outline _bigger(Outline outline) => [
  for (final point in outline) kMarkCentre + (point - kMarkCentre) * 1.25,
];

_Trade _after(_Trade last, Outline body, Outline foot) =>
    (body: alignedTo(last.body, body), foot: alignedTo(last.foot, foot));

/// The outline [trade] changes in, from 0 to [kTradeChanges].
Path tradeMark(double trade) {
  if (trade <= 0 || trade >= kTradeChanges) return _whole;
  final from = trade.floor();
  final a = _trades[from];
  final b = _trades[from + 1];
  return Path()
    ..addPolygon(lerpOutline(a.body, b.body, trade - from), true)
    ..addPolygon(lerpOutline(a.foot, b.foot, trade - from), true);
}

final double _x = kMarkCentre.dx;

(Path, Path) _roller() => (
  _union([
    _box(-160, -50, 130, 70, 26),
    _box(110, -4, 182, 24, 8),
    _box(154, -4, 182, 134, 8),
    _box(-14, 106, 182, 134, 8),
    _box(-14, 106, 14, 184, 4),
  ]),
  _box(-31, 196, 31, 330, 22),
);

(Path, Path) _wrench() {
  final jaw = Path()
    ..addPolygon([
      Offset(_x - 38, -90),
      Offset(_x + 38, -90),
      Offset(_x + 38, 24),
      Offset(_x, 48),
      Offset(_x - 38, 24),
    ], true);
  final head = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: Offset(_x, 20), radius: 98)),
    jaw,
  );
  return (
    _tilt(_union([head, _box(-32, 90, 32, 220, 4)])),
    _tilt(_box(-32, 232, 32, 345, 32)),
  );
}

(Path, Path) _drop() => (_tear(-70, 95, 105), _tear(222, 294, 40));

(Path, Path) _plug() => (
  _union([
    _box(-66, -60, -34, 50, 14),
    _box(34, -60, 66, 50, 14),
    _box(-104, 30, 104, 90, 14),
    Path()..addRRect(
      RRect.fromLTRBAndCorners(
        _x - 88,
        60,
        _x + 88,
        184,
        bottomLeft: const Radius.circular(80),
        bottomRight: const Radius.circular(80),
      ),
    ),
  ]),
  _box(-20, 196, 20, 330, 20),
);

/// A rounded box; x is measured from the middle of the `m`.
Path _box(double left, double top, double right, double bottom, double r) =>
    Path()..addRRect(
      RRect.fromLTRBR(_x + left, top, _x + right, bottom, Radius.circular(r)),
    );

/// A water drop from its tip at [top], round at [middle].
Path _tear(double top, double middle, double radius) => Path()
  ..moveTo(_x, top)
  ..cubicTo(
    _x + radius * .25,
    top + (middle - top) * .35,
    _x + radius,
    middle - radius * .75,
    _x + radius,
    middle,
  )
  ..arcToPoint(Offset(_x - radius, middle), radius: Radius.circular(radius))
  ..cubicTo(
    _x - radius,
    middle - radius * .75,
    _x - radius * .25,
    top + (middle - top) * .35,
    _x,
    top,
  )
  ..close();

Path _union(List<Path> parts) =>
    parts.reduce((a, b) => Path.combine(PathOperation.union, a, b));

/// Held at an angle, the way a wrench is.
Path _tilt(Path path) {
  const angle = math.pi / 5;
  final cos = math.cos(angle);
  final sin = math.sin(angle);
  final Offset(:dx, :dy) = kMarkCentre;
  return path.transform(
    Float64List.fromList([
      cos, sin, 0, 0, //
      -sin, cos, 0, 0, //
      0, 0, 1, 0, //
      dx - cos * dx + sin * dy, dy - sin * dx - cos * dy, 0, 1, //
    ]),
  );
}
