import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import 'door_zoom.dart';

enum _Roof { gable, flat, round, shed }

/// One house on the block, in wordmark units; [wall] and the rest pick a tone.
class _House {
  const _House(this.left, this.width, this.height, this.roof, this.wall);

  final double left;
  final double width;

  /// From the pavement to the eaves.
  final double height;
  final _Roof roof;
  final int wall;

  Rect get walls => Rect.fromLTRB(left, _foot - height, left + width, _foot);
}

/// The pavement: the foot of the `m`.
const double _foot = 281;

/// The block, left to right; ours, with the `m` for a porch, is the third.
const List<_House> _block = [
  _House(-1370, 620, 860, _Roof.shed, 0),
  _House(-720, 600, 640, _Roof.gable, 1),
  _House(-90, 643, 900, _Roof.gable, 2),
  _House(583, 620, 1180, _Roof.flat, 3),
  _House(1233, 600, 720, _Roof.round, 1),
];
const int _ours = 2;

/// A flat block of five houses sliding in behind the launch screen's `m`.
class StreetPainter extends CustomPainter {
  StreetPainter({
    required this.zoom,
    required this.palette,
    required this.slides,
    required this.dusk,
    required this.light,
    required this.neighbourLights,
  });

  static const int houses = 5;

  final DoorZoom zoom;
  final ManoPalette palette;

  /// How far each house still has to slide, 1 to 0.
  final List<double> slides;

  /// How dark our door has gone before it lights up, 0 to 1.
  final double dusk;

  /// How lit our door is, 0 to 1.
  final double light;

  /// How lit everyone else's is: the provider's clients.
  final List<double> neighbourLights;

  static final Path _m = manoWordmarkM();
  static final Path _door = manoWordmarkDoor();

  /// How far off to the right the houses start.
  static const double _from = 3200;

  static const Color _night = ManoColors.scrim;

  @override
  void paint(Canvas canvas, Size size) => zoom.paint(canvas, (canvas, view) {
    canvas.drawRect(view, Paint()..color = palette.flame);

    // The pavement rolls in with the first house.
    final pavement = view.left + slides.first * view.width;
    if (slides.first < 1) {
      canvas
        ..drawRect(
          Rect.fromLTRB(pavement, _foot, view.right, view.bottom),
          Paint()..color = _night,
        )
        ..drawRect(
          Rect.fromLTRB(pavement, _foot, view.right, _foot + 22),
          Paint()..color = palette.clay,
        );
    }

    for (final (i, house) in _block.indexed) {
      if (slides[i] >= 1) continue;
      canvas
        ..save()
        ..translate(slides[i] * _from, 0);
      _house(canvas, house, i);
      canvas.restore();
    }

    if (light > 0) _spill(canvas);
    canvas
      ..drawPath(_m, Paint()..color = Colors.white)
      ..drawPath(
        _door,
        Paint()
          ..color = Color.lerp(
            _night,
            Colors.white,
            light.clamp(0, 1),
          )!.withValues(alpha: dusk),
      );
  });

  void _house(Canvas canvas, _House house, int index) {
    final tones = [palette.stone, palette.clay, palette.ink, palette.sand];
    // Ours stays dark in both themes, so the white porch reads.
    final wall = index == _ours ? _night : tones[house.wall];
    final walls = house.walls;
    final paint = Paint()..color = wall;
    final trim = Paint()
      ..color = index == _ours || house.wall == 1 ? Colors.white : palette.clay;

    canvas.drawRect(walls, paint);
    _roof(canvas, house, paint, trim);
    _windows(canvas, house, index);
    if (index == _ours) return;

    final door = RRect.fromRectAndCorners(
      Rect.fromLTWH(walls.left + 70, _foot - 230, 140, 230),
      topLeft: const Radius.circular(70),
      topRight: const Radius.circular(70),
    );
    canvas.drawRRect(
      door,
      Paint()
        ..color = Color.lerp(_night, Colors.white, neighbourLights[index])!,
    );
  }

  void _roof(Canvas canvas, _House house, Paint wall, Paint trim) {
    final walls = house.walls;
    const over = 34.0;
    switch (house.roof) {
      case _Roof.gable:
        final roof = Path()
          ..moveTo(walls.left - over, walls.top)
          ..lineTo(walls.center.dx, walls.top - 250)
          ..lineTo(walls.right + over, walls.top)
          ..close();
        canvas
          // The chimney goes behind the roof.
          ..drawRect(
            Rect.fromLTWH(walls.right - 190, walls.top - 240, 80, 200),
            wall,
          )
          ..drawPath(roof, trim);
      case _Roof.shed:
        canvas.drawPath(
          Path()
            ..moveTo(walls.left - over, walls.top)
            ..lineTo(walls.left - over, walls.top - 60)
            ..lineTo(walls.right + over, walls.top - 230)
            ..lineTo(walls.right + over, walls.top)
            ..close(),
          trim,
        );
      case _Roof.flat:
        canvas
          ..drawRect(
            Rect.fromLTRB(
              walls.left - over,
              walls.top - 50,
              walls.right + over,
              walls.top,
            ),
            trim,
          )
          // A water tank, as on half the roofs in Colombia.
          ..drawRRect(
            RRect.fromLTRBR(
              walls.right - 240,
              walls.top - 190,
              walls.right - 90,
              walls.top - 50,
              const Radius.circular(24),
            ),
            Paint()..color = _night,
          );
      case _Roof.round:
        canvas.drawArc(
          Rect.fromCenter(
            center: walls.topCenter + const Offset(0, 1),
            width: walls.width,
            height: 420,
          ),
          3.14159,
          3.14159,
          true,
          trim,
        );
    }
  }

  void _windows(Canvas canvas, _House house, int index) {
    final walls = house.walls;
    // Lit panes on our dark house, dark ones on the rest.
    final pane = Paint()
      ..color = index == _ours
          ? Color.lerp(palette.clay, Colors.white, light.clamp(0, 1))!
          : _night;
    const size = Size(130, 170);
    final top = _foot - (index == _ours ? 700 : 560);
    for (var y = top; y > walls.top + 40; y -= 290) {
      for (final x in [walls.left + 110, walls.right - 110 - size.width]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Offset(x, y) & size,
            const Radius.circular(14),
          ),
          pane,
        );
      }
    }
    if (index == _ours) return;
    canvas.drawRRect(
      RRect.fromLTRBR(
        walls.right - 290,
        _foot - 230,
        walls.right - 80,
        _foot - 90,
        const Radius.circular(14),
      ),
      pane,
    );
  }

  /// Light from our open door across the pavement.
  void _spill(Canvas canvas) {
    final reach = 520 * light;
    canvas.drawPath(
      Path()
        ..moveTo(182, _foot)
        ..lineTo(280, _foot)
        ..lineTo(280 + reach * 0.42, _foot + reach)
        ..lineTo(182 - reach * 0.42, _foot + reach)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.22 * light),
    );
  }

  @override
  bool shouldRepaint(StreetPainter old) =>
      old.zoom != zoom ||
      old.palette != palette ||
      old.dusk != dusk ||
      old.light != light ||
      !listEquals(old.slides, slides) ||
      !listEquals(old.neighbourLights, neighbourLights);
}
