import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_lockup.dart';
import '../../mano_logo_paths.g.dart';
import '../cortina/opening_stage.dart';

/// Where the camera stands: against the flame wall, then across the street.
///
/// Houses are measured in launch-frame pixels, from the foot of our `m`.
@immutable
class StreetCamera {
  const StreetCamera({required this.screen, required this.back});

  final Size screen;

  /// How far the camera has pulled back, 0 to 1.
  final double back;

  static const double _farZoom = 0.4;

  /// Where the pavement ends up, down the screen.
  static const double _farGround = 0.62;

  static const double _m = ManoLockup.preferredOpeningHeight;

  /// Neighbours as (width in screens, height in homes), outwards from ours.
  static const List<(double, double)> _left = [(0.62, 0.66), (0.62, 0.86)];
  static const List<(double, double)> _right = [(0.62, 0.8), (0.62, 0.58)];

  /// How much bigger the neighbours' arches are drawn, so a lit door shows.
  static const double _neighbourArch = 1.6;

  /// How round the roofs are.
  double get roof => screen.width * 0.3;

  /// [roof], as it looks from here.
  double get corner => roof * zoom;

  double get zoom => 1 + (_farZoom - 1) * back;

  double get ground {
    final near = (screen.height + _m) / 2;
    return near + (screen.height * _farGround - near) * back;
  }

  /// The flame house: just big enough to fill the launch frame.
  Rect get home {
    final half = screen.width * 0.55;
    return Rect.fromLTRB(-half, -(screen.height + _m) / 2 - roof, half, 0);
  }

  /// The rest of the street: two houses each side, left then right.
  List<Rect> get neighbours {
    final houses = <Rect>[];
    var x = home.left;
    for (final (width, height) in _left) {
      final left = x - width * screen.width;
      houses.add(Rect.fromLTRB(left, home.top * height, x, 0));
      x = left;
    }
    x = home.right;
    for (final (width, height) in _right) {
      final right = x + width * screen.width;
      houses.add(Rect.fromLTRB(x, home.top * height, right, 0));
      x = right;
    }
    return houses;
  }

  /// Where the `m` in the foot of [house] starts, and its size per wordmark unit.
  (Offset, double) logoOf(Rect house) {
    final (left, right) = kManoWordmarkGlyphExtents.first;
    final scale =
        _m / kManoWordmarkSize.height * (house == home ? 1 : _neighbourArch);
    return (
      Offset(
        house.center.dx - (left + right) / 2 * scale,
        -kManoWordmarkSize.height * scale,
      ),
      scale,
    );
  }

  /// The door inside that `m`.
  Rect doorOf(Rect house) {
    final door = manoWordmarkDoor().getBounds();
    final (at, scale) = logoOf(house);
    return at + door.topLeft * scale & door.size * scale;
  }

  /// [rect], from the street to the screen.
  Rect project(Rect rect) => Rect.fromLTRB(
    screen.width / 2 + rect.left * zoom,
    ground + rect.top * zoom,
    screen.width / 2 + rect.right * zoom,
    ground + rect.bottom * zoom,
  );
}

/// The street the `m` turns out to live on, [ms] into pulling back.
///
/// A [descriptor] means the provider's street: every client has a light on.
class FachadaStreet extends StatelessWidget {
  const FachadaStreet({
    required this.ms,
    this.descriptor,
    this.gone = 0,
    super.key,
  });

  final double ms;
  final String? descriptor;

  /// How far down off the screen the street is, 0 to 1.
  final double gone;

  static const double _pullFrom = 150;
  static const double _pullUntil = 800;
  static const double _lightsFrom = 560;
  static const double _lightGap = 60;

  /// How lit neighbour [index]'s door is; one comes on after another.
  double _light(int index) {
    if (descriptor == null) return 0;
    final from = _lightsFrom + index * _lightGap;
    return span(ms, from, from + _lightGap);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final screen = constraints.biggest;
      final camera = StreetCamera(
        screen: screen,
        back: ManoMotion.travel.transform(span(ms, _pullFrom, _pullUntil)),
      );
      final skyShows =
          camera.project(camera.home).top + gone * screen.height > 0;
      final descriptor = this.descriptor;

      return AnnotatedRegion(
        value: openingStatusBar(
          over: skyShows ? Theme.of(context).brightness : Brightness.dark,
        ),
        child: FractionalTranslation(
          translation: Offset(0, gone),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _StreetPainter(
                    camera: camera,
                    palette: context.palette,
                    lights: [for (var i = 0; i < 4; i++) _light(i)],
                  ),
                ),
              ),
              if (descriptor != null && !screen.isEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top: camera.ground + ManoSpacing.lg,
                  child: Opacity(
                    opacity: span(ms, _lightsFrom, _pullUntil),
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
          ),
        ),
      );
    },
  );
}

class _StreetPainter extends CustomPainter {
  _StreetPainter({
    required this.camera,
    required this.palette,
    required this.lights,
  });

  final StreetCamera camera;
  final ManoPalette palette;

  /// How lit each neighbour's door is, 0 to 1.
  final List<double> lights;

  /// How deep our house stands in the pavement.
  static const double _footing = 8;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas
      ..drawRect(Offset.zero & size, Paint()..color = palette.paper)
      ..drawRect(
        Rect.fromLTRB(0, camera.ground, size.width, size.height),
        Paint()..color = palette.flame,
      )
      ..save()
      ..translate(size.width / 2, camera.ground)
      ..scale(camera.zoom);

    if (camera.back > 0) {
      final walls = [palette.clay, palette.stone, palette.stone, palette.sand];
      for (final (i, house) in camera.neighbours.indexed) {
        _house(canvas, house, walls[i], palette.ink.withValues(alpha: 0.16));
        if (lights[i] > 0) {
          _logo(
            canvas,
            house,
            manoWordmarkDoor(),
            (walls[i] == palette.clay ? Colors.white : palette.flame)
                .withValues(alpha: lights[i]),
          );
        }
      }
    }
    _house(canvas, camera.home, palette.flame, Colors.white);

    canvas.restore();
  }

  void _house(Canvas canvas, Rect house, Color wall, Color arch) {
    final roof = Radius.circular(camera.roof);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        // Our house runs into the pavement, which is the same flame: no seam.
        house == camera.home
            ? house.expandToInclude(house.shift(const Offset(0, _footing)))
            : house,
        topLeft: roof,
        topRight: roof,
      ),
      Paint()..color = wall,
    );
    _logo(canvas, house, manoWordmarkM(), arch);
  }

  void _logo(Canvas canvas, Rect house, Path path, Color color) {
    final (at, scale) = camera.logoOf(house);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale)
      ..drawPath(path, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_StreetPainter old) =>
      old.camera.screen != camera.screen ||
      old.camera.back != camera.back ||
      old.palette != palette ||
      !listEquals(old.lights, lights);
}
