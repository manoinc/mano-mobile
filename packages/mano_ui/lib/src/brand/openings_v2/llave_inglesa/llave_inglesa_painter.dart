import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';

/// The `m`'s door as a nut, and a wrench that unscrews the flame with it.
class LlaveInglesaPainter extends CustomPainter {
  LlaveInglesaPainter({
    required this.flame,
    required this.steel,
    required this.zoom,
    required this.nut,
    required this.grip,
    required this.firstTurn,
    required this.secondTurn,
  });

  final Color flame;
  final Color steel;

  /// How much bigger than its launch size the `m` is.
  final double zoom;

  /// How far the door has become a nut, 0 to 1.
  final double nut;

  /// How far the wrench has come in from the side, 0 to 1.
  final double grip;

  /// The turns, 0 to 1 each: down to a nut around the `m`, then to nothing.
  final double firstTurn;
  final double secondTurn;

  /// The nut's middle, and its middle-to-corner, in wordmark units.
  static const Offset _centre = Offset(231, 231.5);
  static const double _corner = 60;

  /// The middle of the `m`, which stays on the middle of the screen.
  static final Offset _markCentre = Offset(
    (kManoWordmarkGlyphExtents.first.$1 + kManoWordmarkGlyphExtents.first.$2) /
        2,
    kManoWordmarkSize.height / 2,
  );

  /// The flame left after one turn: just wider than the `m`, in those units.
  static const double _around = 400;

  /// Middle-to-flat, for a middle-to-corner of 1.
  static final double _flat = math.sqrt(3) / 2;

  static final Path _door = manoWordmarkDoor();
  static final Path _arch = Path.combine(
    PathOperation.difference,
    manoWordmarkM(),
    _door,
  ).shift(-_centre);

  static const int _points = 72;
  static final List<Offset> _doorOutline = _resample(_door.shift(-_centre));
  static final List<Offset> _nutOutline = _resample(_hexagon(_corner));

  /// A flat-topped hexagon, wound from its top left like the generated door.
  static Path _hexagon(double corner) => Path()
    ..addPolygon([
      for (var i = 0; i < 6; i++)
        Offset.fromDirection(-(i + 2) * math.pi / 3, corner),
    ], true);

  /// Evenly spaced points along the outline, so any two shapes can be mixed.
  static List<Offset> _resample(Path path) {
    final metric = path.computeMetrics().first;
    return [
      for (var i = 0; i < _points; i++)
        metric.getTangentForOffset(metric.length * i / _points)!.position,
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final camera = DoorCamera(screen: size, letters: 0, open: 0);
    final middle = size.center(Offset.zero);
    final scale = camera.scale * zoom;
    final pivot = middle + (_centre - _markCentre) * scale;

    // The hexagon that still covers the farthest corner of the screen.
    final whole =
        Offset(size.width / 2, size.height / 2 + (pivot - middle).dy).distance /
        _flat /
        scale;
    final left = 1 - secondTurn;
    if (left <= 0) return;
    final angle = -(firstTurn + secondTurn) * math.pi / 3;

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(pivot.dx, pivot.dy)
      ..scale(scale * left);

    final ground = _hexagon(whole + (_around - whole) * firstTurn)
        .transform(Matrix4.rotationZ(angle).storage);
    final white = Paint()..color = Colors.white;
    canvas
      ..drawPath(ground, Paint()..color = flame)
      ..drawPath(_arch, white)
      ..save()
      ..rotate(angle)
      ..drawPath(_nutPath(), white)
      ..drawCircle(Offset.zero, 25 * nut, Paint()..color = flame)
      ..restore();

    if (grip > 0) {
      final beside = size.width / scale;
      final slid = Matrix4.rotationZ(angle)
        ..translateByDouble((1 - grip) * beside, 0, 0, 1);
      final wrench = _wrench.transform(slid.storage);
      // A flame edge, only over the flame, keeps the steel off the white.
      canvas
        ..save()
        ..clipPath(ground)
        ..drawPath(
          wrench,
          Paint()
            ..color = flame
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 14,
        )
        ..restore()
        ..drawPath(wrench, Paint()..color = steel);
    }
    canvas.restore();
  }

  Path _nutPath() => Path()
    ..addPolygon([
      for (var i = 0; i < _points; i++)
        Offset.lerp(_doorOutline[i], _nutOutline[i], nut)!,
    ], true);

  /// Jaws around the origin, open to the left, and a handle to the right.
  static final Path _wrench = Path.combine(
    PathOperation.difference,
    Path.combine(
      PathOperation.union,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(22, 0), radius: 104)),
      Path()..addRRect(
        RRect.fromLTRBR(80, -31, 560, 31, const Radius.circular(31)),
      ),
    ),
    Path()
      // Nut-shaped at the back, so the jaws close on three of its sides.
      ..addPolygon([
        const Offset(-140, -55),
        const Offset(32, -55),
        const Offset(64, 0),
        const Offset(32, 55),
        const Offset(-140, 55),
      ], true)
      ..addOval(Rect.fromCircle(center: const Offset(524, 0), radius: 13)),
  );

  @override
  bool shouldRepaint(LlaveInglesaPainter old) =>
      old.flame != flame ||
      old.steel != steel ||
      old.zoom != zoom ||
      old.nut != nut ||
      old.grip != grip ||
      old.firstTurn != firstTurn ||
      old.secondTurn != secondTurn;
}
