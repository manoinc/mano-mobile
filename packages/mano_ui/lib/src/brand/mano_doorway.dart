import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/mano_motion.dart';
import '../theme/mano_theme.dart';
import 'mano_lockup.dart';
import 'mano_logo_paths.g.dart';
import 'mano_wordmark.dart';

/// Where the camera stands: it spells the word, then walks through the `m`'s
/// door until the door is all there is.
@immutable
class DoorCamera {
  const DoorCamera({
    required this.screen,
    required this.letters,
    required this.open,
  });

  final Size screen;

  /// How much of the word has arrived, 0 to 1.
  final double letters;

  /// How far through the door the camera is, 0 to 1.
  final double open;

  /// The biggest plain rectangle inside the door, clear of its rounded top.
  static const Rect doorOpening = Rect.fromLTRB(182, 194, 280, 279);

  double get _restingScale {
    final height = _lerp(
      ManoLockup.preferredOpeningHeight,
      ManoLockup.openingHeightFor(screen.width),
      ManoMotion.entrance.transform(letters),
    );
    return height / kManoWordmarkSize.height;
  }

  /// The scale at which the door covers the whole screen.
  double get _insideScale => math.max(
    screen.width / doorOpening.width,
    screen.height / doorOpening.height,
  );

  /// How many times bigger everything gets on the way in.
  double get _approach => _insideScale / _restingScale;

  /// Pixels per wordmark unit; geometric, so the approach feels like walking.
  double get scale =>
      _restingScale *
      math.pow(_approach, ManoMotion.travel.transform(open)).toDouble();

  /// Where the wordmark's top-left corner lands on screen.
  Offset get origin {
    final centre = screen.center(Offset.zero);
    final (left, right) = kManoWordmarkGlyphExtents.first;

    // The phone's still centres the m; the finished word centres itself.
    final anchor = Offset(
      _lerp(
        (left + right) / 2,
        kManoWordmarkSize.width / 2,
        ManoMotion.entrance.transform(letters),
      ),
      kManoWordmarkSize.height / 2,
    );
    final resting = centre - anchor * _restingScale;
    if (open <= 0) return resting;

    // One fixed point on screen, chosen so the door ends dead centre.
    final door = resting + doorOpening.center * _restingScale;
    final focus = (door * _approach - centre) / (_approach - 1);
    final doorNow = focus + (door - focus) * (scale / _restingScale);
    return doorNow - doorOpening.center * scale;
  }

  /// [rect], from wordmark coordinates to the screen.
  Rect project(Rect rect) => Rect.fromLTRB(
    origin.dx + rect.left * scale,
    origin.dy + rect.top * scale,
    origin.dx + rect.right * scale,
    origin.dy + rect.bottom * scale,
  );
}

/// White `mano` on flame, with a door in the `m` that opens onto whatever is
/// behind this widget. Stateless: [ManoOpening] owns the clock.
class ManoDoorway extends StatelessWidget {
  const ManoDoorway({
    required this.letters,
    required this.open,
    this.descriptor,
    this.descriptorArrival = 0,
    super.key,
  });

  final double letters;
  final double open;

  /// A second line under the word, such as "Profesionales".
  final String? descriptor;

  /// How far through arriving [descriptor] is, 0 to 1.
  final double descriptorArrival;

  /// The descriptor is gone by here, before the camera has moved far.
  static const double _descriptorGone = 0.25;

  /// How far below its place the descriptor starts.
  static const double _descriptorRise = 8;

  @override
  Widget build(BuildContext context) {
    final descriptor = this.descriptor;

    return Semantics(
      label: ['Mano', ?descriptor].join(' '),
      image: true,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final camera = DoorCamera(
            screen: constraints.biggest,
            letters: letters,
            open: open,
          );

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DoorwayPainter(
                    camera: camera,
                    ground: context.palette.flame,
                  ),
                ),
              ),
              if (descriptor != null && !constraints.biggest.isEmpty)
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
                        (1 - open / _descriptorGone).clamp(0.0, 1.0),
                    child: Text(
                      descriptor,
                      textAlign: TextAlign.center,
                      // Part of the lockup, so it scales with the logo, not the text setting.
                      textScaler: TextScaler.noScaling,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white),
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

class _DoorwayPainter extends CustomPainter {
  _DoorwayPainter({required this.camera, required this.ground});

  final DoorCamera camera;
  final Color ground;

  /// The door stays a white block until it is big enough to see through.
  static const double _doorClearFrom = 0.4;
  static const double _doorClearUntil = 0.65;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final scale = camera.scale;
    final origin = camera.origin;
    final screen = Rect.fromLTWH(
      -origin.dx / scale,
      -origin.dy / scale,
      size.width / scale,
      size.height / scale,
    );

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(origin.dx, origin.dy)
      ..scale(scale);

    if (camera.open <= 0) {
      // Shut: solid, so no hairline of the app shows around the door.
      canvas.drawRect(screen, Paint()..color = ground);
      _letters(canvas, from: 0);
    } else {
      final door = manoWordmarkDoor();
      canvas
        ..drawPath(
          _without(door, Path()..addRect(screen)),
          Paint()..color = ground,
        )
        ..drawPath(
          _without(door, manoWordmarkM()),
          Paint()..color = Colors.white,
        );
      _letters(canvas, from: 1);

      final fill =
          (_doorClearUntil - camera.open) / (_doorClearUntil - _doorClearFrom);
      if (fill > 0) {
        canvas.drawPath(
          door,
          Paint()..color = Colors.white.withValues(alpha: math.min(1, fill)),
        );
      }
    }

    canvas.restore();
  }

  void _letters(Canvas canvas, {required int from}) {
    for (var i = from; i < kManoWordmarkGlyphs.length; i++) {
      ManoWordmark.paintGlyph(
        canvas,
        i,
        ManoWordmark.glyphProgress(i, camera.letters),
        Colors.white,
      );
    }
  }

  /// [path] with [door] cut out of it; even-odd turns the overlap into a hole.
  static Path _without(Path door, Path path) => Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(path, Offset.zero)
    ..addPath(door, Offset.zero);

  @override
  bool shouldRepaint(_DoorwayPainter old) =>
      old.camera.screen != camera.screen ||
      old.camera.letters != camera.letters ||
      old.camera.open != camera.open ||
      old.ground != ground;
}

/// `dart:ui` has one of these, but nullable in and out.
double _lerp(double a, double b, double t) => a + (b - a) * t;
