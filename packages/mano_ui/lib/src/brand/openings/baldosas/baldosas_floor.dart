import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../mano_wordmark.dart';

/// White `mano` on a floor of flame tiles that turn over; the opening owns the clock.
class BaldosasFloor extends StatelessWidget {
  const BaldosasFloor({
    required this.letters,
    required this.wave,
    required this.fromBottom,
    this.descriptor,
    this.descriptorArrival = 0,
    super.key,
  });

  /// How much of the word has arrived, 0 to 1.
  final double letters;

  /// How far the wave has crossed the floor, 0 to 1.
  final double wave;

  /// Whether the wave starts at the bottom edge instead of the `m`.
  final bool fromBottom;

  final String? descriptor;
  final double descriptorArrival;

  /// How far below its place the descriptor starts.
  static const double _descriptorRise = 8;

  /// The descriptor is gone by here, before the tiles under it turn.
  static const double _descriptorGone = 0.15;

  @override
  Widget build(BuildContext context) {
    final descriptor = this.descriptor;

    return Semantics(
      label: ['Mano', ?descriptor].join(' '),
      image: true,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screen = constraints.biggest;
          final camera = DoorCamera(screen: screen, letters: letters, open: 0);

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _FloorPainter(
                    camera: camera,
                    wave: wave,
                    fromBottom: fromBottom,
                    front: context.palette.flame,
                    back: context.palette.clay,
                  ),
                ),
              ),
              if (descriptor != null && !screen.isEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top:
                      camera.project(Offset.zero & kManoWordmarkSize).bottom +
                      ManoSpacing.md +
                      (1 - descriptorArrival) * _descriptorRise,
                  child: Opacity(
                    opacity:
                        descriptorArrival *
                        (1 - wave / _descriptorGone).clamp(0.0, 1.0),
                    child: Text(
                      descriptor,
                      textAlign: TextAlign.center,
                      // Part of the lockup, so it scales with the logo, not the text setting.
                      textScaler: TextScaler.noScaling,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The floor: square tiles, about five across a phone, covering [screen].
List<Rect> baldosasTiles(Size screen) {
  if (screen.isEmpty) return const [];
  final target = math.max(_smallestTile, screen.shortestSide / _tilesAcross);
  final side = screen.width / math.max(1, (screen.width / target).round());
  final columns = (screen.width / side).round();
  final rows = (screen.height / side).ceil();
  return [
    for (var row = 0; row < rows; row++)
      for (var column = 0; column < columns; column++)
        Rect.fromLTWH(column * side, row * side, side, side),
  ];
}

const double _smallestTile = 64;
const int _tilesAcross = 5;

/// The share of the wave one tile spends turning.
const double _turnShare = 0.45;

/// How far over the tile centred at [tile] is, 0 flat to 1 turned.
double baldosaTurn({
  required Offset tile,
  required Size screen,
  required Offset origin,
  required bool fromBottom,
  required double wave,
}) {
  final double distance;
  if (fromBottom) {
    distance = 1 - tile.dy / screen.height;
  } else {
    final furthest = Offset(
      math.max(origin.dx, screen.width - origin.dx),
      math.max(origin.dy, screen.height - origin.dy),
    ).distance;
    distance = (tile - origin).distance / furthest;
  }
  // The last row can hang off the screen, hence the clamp.
  final start = distance.clamp(0.0, 1.0) * (1 - _turnShare);
  return ((wave - start) / _turnShare).clamp(0.0, 1.0);
}

class _FloorPainter extends CustomPainter {
  _FloorPainter({
    required this.camera,
    required this.wave,
    required this.fromBottom,
    required this.front,
    required this.back,
  });

  final DoorCamera camera;
  final double wave;
  final bool fromBottom;
  final Color front;
  final Color back;

  /// How much smaller a tile's far edge looks when it stands on end.
  static const double _depth = 0.18;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.clipRect(Offset.zero & size);

    if (wave <= 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = front);
      _word(canvas);
      return;
    }

    final word = camera.project(Offset.zero & kManoWordmarkSize);
    final (left, right) = kManoWordmarkGlyphExtents.first;
    final m = camera
        .project(Rect.fromLTRB(left, 0, right, kManoWordmarkSize.height))
        .center;

    for (final tile in baldosasTiles(size)) {
      final turn = baldosaTurn(
        tile: tile.center,
        screen: size,
        origin: m,
        fromBottom: fromBottom,
        wave: wave,
      );
      if (turn < 1) _tile(canvas, tile, turn, hasWord: word.overlaps(tile));
    }
  }

  void _tile(Canvas canvas, Rect tile, double turn, {required bool hasWord}) {
    final flat = Paint()
      ..color = front
      ..isAntiAlias = false;

    if (turn <= 0) {
      canvas.drawRect(tile, flat);
      if (hasWord) _face(canvas, tile, null, flat, hasWord: true);
      return;
    }

    final over = ManoMotion.travel.transform(turn);
    final clay = Paint()
      ..color = back
      ..isAntiAlias = false;

    if (over < 0.5) {
      // The flame face lifts away and shows the clay under it.
      canvas.drawRect(tile, clay);
      _face(canvas, tile, _tilt(tile, over * math.pi), flat, hasWord: hasWord);
    } else {
      // The other face is the app itself, seen through a widening gap in the clay.
      final tilt = _tilt(tile, (over - 1) * math.pi);
      final gap = [
        for (final corner in [
          tile.topLeft,
          tile.topRight,
          tile.bottomRight,
          tile.bottomLeft,
        ])
          MatrixUtils.transformPoint(tilt, corner),
      ];
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(tile)
          ..addPolygon(gap, true),
        clay,
      );
    }
  }

  void _face(
    Canvas canvas,
    Rect tile,
    Matrix4? tilt,
    Paint paint, {
    required bool hasWord,
  }) {
    canvas.save();
    if (tilt != null) canvas.transform(tilt.storage);
    canvas.drawRect(tile, paint);
    if (hasWord) {
      canvas.clipRect(tile, doAntiAlias: false);
      _word(canvas);
    }
    canvas.restore();
  }

  /// A turn of [angle] about the tile's own middle, never spilling past its edges.
  Matrix4 _tilt(Rect tile, double angle) {
    final fit = 1 - _depth * math.sin(angle).abs();
    final turned = Matrix4.identity()
      ..setEntry(3, 2, _depth / (tile.width / 2));
    // Tiles tip the way the wave travels.
    fromBottom ? turned.rotateX(angle) : turned.rotateY(angle);
    return Matrix4.translationValues(tile.center.dx, tile.center.dy, 0)
      ..multiply(Matrix4.diagonal3Values(fit, fit, 1))
      ..multiply(turned)
      ..multiply(
        Matrix4.translationValues(-tile.center.dx, -tile.center.dy, 0),
      );
  }

  void _word(Canvas canvas) {
    canvas
      ..save()
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.scale);
    for (var i = 0; i < kManoWordmarkGlyphs.length; i++) {
      ManoWordmark.paintGlyph(
        canvas,
        i,
        ManoWordmark.glyphProgress(i, camera.letters),
        Colors.white,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FloorPainter old) =>
      old.camera.screen != camera.screen ||
      old.camera.letters != camera.letters ||
      old.wave != wave ||
      old.fromBottom != fromBottom ||
      old.front != front ||
      old.back != back;
}
