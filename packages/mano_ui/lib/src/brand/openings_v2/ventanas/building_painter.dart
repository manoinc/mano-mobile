import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_lockup.dart';
import '../../mano_logo_paths.g.dart';
import '../caja_herramientas/tool_shapes.dart';
import '../cuadra/door_zoom.dart';

/// Which window is where: nine, in rows from the top of the building.
abstract final class BuildingWindows {
  static const int perSide = 3;
  static const int count = perSide * perSide;

  static const double _size = 52;
  static const double _pitch = 68;
  static const double _span = _pitch * (perSide - 1) + _size;

  /// How far the lowest row sits above the `m`.
  static const double _aboveLogo = 24;

  static double get _bottom =>
      -ManoLockup.preferredOpeningHeight / 2 - _aboveLogo;

  /// Window [index], in pixels from the middle of the screen.
  static Rect at(int index) => Rect.fromLTWH(
    -_span / 2 + index % perSide * _pitch,
    _bottom - _span + index ~/ perSide * _pitch,
    _size,
    _size,
  );

  /// The walls around them, down to the foot of the `m`.
  static Rect get walls => Rect.fromLTRB(
    -_span / 2 - 24,
    _bottom - _span - 24,
    _span / 2 + 24,
    ManoLockup.preferredOpeningHeight / 2,
  );
}

/// A dark building rises behind the `m`; its windows light up with a trade in
/// each, the walls glow to flame, and the windows grow into the app.
class BuildingPainter extends CustomPainter {
  BuildingPainter({
    required this.palette,
    required this.ground,
    required this.risen,
    required this.lights,
    required this.glow,
    required this.seeThrough,
    required this.widen,
  });

  final ManoPalette palette;

  /// How far up the pavement has come, 0 to 1.
  final double ground;

  /// How far up out of the pavement the building is, 0 to 1.
  final double risen;

  /// How lit each window is, 0 to 1.
  final List<double> lights;

  /// How far the walls have turned to flame, 0 to 1.
  final double glow;

  /// How far the lit panes have cleared to show the app, 0 to 1.
  final double seeThrough;

  /// How far each window is from its place to its ninth of the screen, 0 to 1.
  final double widen;

  // Dark in both themes: it is dusk, and the white `m` has to read.
  static const Color _dusk = ManoColors.scrim;

  /// Lit in this order, so it looks like neighbours rather than a loading bar.
  static const List<int> lightingOrder = [4, 0, 5, 7, 2, 3, 8, 1, 6];

  static final Path _m = manoWordmarkM();

  static final List<Path> _glyphs = [
    ToolShapes.wrench,
    ToolShapes.drop,
    ToolShapes.key,
    ToolShapes.roller,
    ToolShapes.bolt,
    ToolShapes.hammer,
    ToolShapes.plug,
    ToolShapes.brush,
    ToolShapes.screwdriver,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = Rect.fromCenter(
      center: Offset.zero,
      width: size.width,
      height: size.height,
    );
    final windows = [
      for (var i = 0; i < BuildingWindows.count; i++) _window(i, screen),
    ];

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..save();
    if (seeThrough > 0) {
      final holes = Path();
      for (final window in windows) {
        holes.addRRect(window);
      }
      // A real difference: once the panes overlap, even-odd would fill them in.
      canvas.clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(screen.inflate(20)),
          holes,
        ),
      );
    }
    canvas.drawRect(screen, Paint()..color = palette.flame);
    if (ground > 0) _street(canvas, screen);
    if (risen > 0 && widen <= 0) {
      for (final (i, window) in windows.indexed) {
        _dark(canvas, window, i);
      }
    }
    _logo(canvas);
    canvas.restore();

    for (final (i, window) in windows.indexed) {
      _lit(canvas, window, i);
    }
    canvas.restore();
  }

  /// Window [index], from its place in the wall to its ninth of the [screen].
  RRect _window(int index, Rect screen) {
    const side = BuildingWindows.perSide;
    final cell = Rect.fromLTWH(
      screen.left + index % side * screen.width / side,
      screen.top + index ~/ side * screen.height / side,
      screen.width / side,
      screen.height / side,
    );
    return RRect.fromRectAndRadius(
      // Aimed past its ninth, so the gaps close before the app is handed over.
      Rect.lerp(BuildingWindows.at(index), cell.inflate(12), widen)!,
      Radius.circular(ManoRadius.sm * (1 - widen)),
    );
  }

  void _street(Canvas canvas, Rect screen) {
    final walls = BuildingWindows.walls;
    final sunk = (1 - risen) * (walls.height + 60);
    final wall = Paint()..color = Color.lerp(_dusk, palette.flame, glow)!;
    final beside = Paint()
      ..color = Color.lerp(palette.clay, palette.flame, glow)!;

    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(screen.left, screen.top, screen.right, walls.bottom),
      )
      ..translate(0, sunk)
      // Neighbours, lower and further off.
      ..drawRect(
        Rect.fromLTRB(screen.left, walls.top + 130, walls.left, walls.bottom),
        beside,
      )
      ..drawRect(
        Rect.fromLTRB(walls.right, walls.top + 76, screen.right, walls.bottom),
        beside,
      )
      ..drawRect(walls, wall)
      ..drawRect(
        Rect.fromLTRB(
          walls.left - 8,
          walls.top - 12,
          walls.right + 8,
          walls.top,
        ),
        wall,
      )
      // An aerial on the roof.
      ..drawRect(Rect.fromLTWH(walls.left + 34, walls.top - 52, 4, 42), wall)
      ..drawRect(Rect.fromLTWH(walls.left + 22, walls.top - 46, 28, 4), wall)
      ..restore()
      // The pavement comes up first, for the building to stand on.
      ..drawRect(
        Rect.fromLTRB(
          screen.left,
          screen.bottom + (walls.bottom - screen.bottom) * ground,
          screen.right,
          screen.bottom,
        ),
        wall,
      );
  }

  /// An unlit pane, riding up with the wall.
  void _dark(Canvas canvas, RRect window, int index) {
    if (lights[index] >= 1) return;
    final walls = BuildingWindows.walls;
    final sunk = (1 - risen) * (walls.height + 60);
    canvas
      ..save()
      ..clipRect(walls)
      ..drawRRect(
        window.shift(Offset(0, sunk)),
        Paint()..color = palette.clay.withValues(alpha: 0.4 * (1 - glow)),
      )
      ..restore();
  }

  void _lit(Canvas canvas, RRect window, int index) {
    final light = lights[index];
    if (light <= 0 || seeThrough >= 1) return;
    canvas.drawRRect(
      window,
      Paint()..color = Colors.white.withValues(alpha: light * (1 - seeThrough)),
    );

    // The trade pops in with the light, and is gone before the pane clears.
    final grown = Curves.easeOutBack.transform(light) * (1 - seeThrough);
    if (grown <= 0) return;
    final scale = 0.32 * grown;
    canvas
      ..save()
      ..translate(window.center.dx, window.center.dy)
      ..scale(scale)
      ..translate(-50, -50)
      ..drawPath(
        _glyphs[index],
        Paint()..color = Color.lerp(_dusk, palette.flame, glow)!,
      )
      ..restore();
  }

  void _logo(Canvas canvas) => canvas
    ..save()
    ..scale(DoorZoom.launchScale)
    ..translate(-DoorZoom.middle.dx, -DoorZoom.middle.dy)
    ..drawPath(_m, Paint()..color = Colors.white)
    ..restore();

  @override
  bool shouldRepaint(BuildingPainter old) =>
      old.palette != palette ||
      old.ground != ground ||
      old.risen != risen ||
      old.glow != glow ||
      old.seeThrough != seeThrough ||
      old.widen != widen ||
      !listEquals(old.lights, lights);
}
