import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_theme.dart';
import '../mano_logo_paths.g.dart';
import '../openings/arco/opening_stage.dart';
import 'puerta_casa/mark_view.dart';

/// Splash direction "La mirilla" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningMirilla extends StatelessWidget {
  const ManoOpeningMirilla({
    required this.child,
    this.animate = true,
    this.ready = true,
    this.descriptor,
    this.onFirstFrame,
    super.key,
  });

  final Widget child;
  final bool animate;
  final bool ready;
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  /// How far out of focus the app starts, in logical pixels.
  static const double _blur = 10;

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 750),
    open: const Duration(milliseconds: 700),
    placeChild: (clock, child) => LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        final grown = _grown(clock);
        final blur = _blur * (1 - clock.opening(80, 580));
        final lens = _Lens.at(screen, grown);

        // Only what the lens shows is worth blurring.
        return ClipRect(
          clipper: grown < 1 ? _LensClip(lens) : null,
          child: ImageFiltered(
            enabled: blur > 0,
            imageFilter: ui.ImageFilter.blur(
              sigmaX: blur,
              sigmaY: blur,
              tileMode: TileMode.decal,
            ),
            child: Transform.scale(scale: lens.appScale(screen), child: child),
          ),
        );
      },
    ),
    scene: (clock) => MarkScene(
      view: (screen) => MarkView.between(
        MarkView.between(
          MarkView.resting(screen),
          MarkView.spanning(screen, _Lens.inDoor, 0.86),
          ManoMotion.travel.transform(clock.arriving(60, 440)),
        ),
        MarkView.spanning(screen, _Lens.inDoor, 1.5),
        _grown(clock),
      ),
      painter: (view) => _PeepholePainter(
        view: view,
        flame: context.palette.flame,
        lens: ManoMotion.entrance.transform(clock.arriving(300, 540)),
        glint: ManoMotion.travel.transform(clock.arriving(440, 750)),
        looking: clock.opened > 0,
        dark: 1 - clock.opening(0, 200),
        grown: _grown(clock),
      ),
      descriptor: descriptor,
      arrival: ManoMotion.entrance.transform(clock.arriving(460, 700)),
      leaving: clock.opening(0, 180),
    ),
    child: child,
  );

  /// How far the lens has grown towards the whole screen, 0 to 1.
  static double _grown(OpeningClock clock) =>
      ManoMotion.travel.transform(clock.opening(120, 700));
}

/// The peephole on screen: in the middle of the door, then over everything.
@immutable
class _Lens {
  const _Lens(this.centre, this.radius);

  /// The lens [grown] of the way from the door to the whole [screen].
  factory _Lens.at(Size screen, double grown) {
    final whole = screen.bottomRight(Offset.zero).distance / 2;
    final small =
        screen.width * 0.86 / kManoWordmarkGlyphExtents.first.$2 * inDoorRadius;
    if (small <= 0) return const _Lens(Offset.zero, 0);
    // Geometric, so it grows as something coming closer does.
    return _Lens(
      screen.center(Offset.zero),
      small * math.pow(whole * _margin / small, grown),
    );
  }

  final Offset centre;
  final double radius;

  /// Where it sits in the door, in the mark's units.
  static const Offset inDoor = Offset(231, 230);
  static const double inDoorRadius = 27;

  /// Clears the corners along with the ring.
  static const double _margin = 1.05;

  /// How much wider than the lens the app stays, so its edge never shows.
  static const double _bleed = 1.3;

  /// The app's size: small enough to be seen far off, then its own.
  double appScale(Size screen) =>
      screen.isEmpty ? 1 : math.min(1, 2 * radius * _bleed / screen.width);
}

class _LensClip extends CustomClipper<Rect> {
  const _LensClip(this.lens);

  final _Lens lens;

  @override
  Rect getClip(Size size) =>
      Rect.fromCircle(center: lens.centre, radius: lens.radius);

  @override
  bool shouldReclip(_LensClip old) => old.lens.radius != lens.radius;
}

/// Flame and the `m`, with a glass peephole to look through.
class _PeepholePainter extends CustomPainter {
  _PeepholePainter({
    required this.view,
    required this.flame,
    required this.lens,
    required this.glint,
    required this.looking,
    required this.dark,
    required this.grown,
  });

  final MarkView view;
  final Color flame;

  /// How far the lens has opened in the door, 0 to 1.
  final double lens;

  /// How far a glint has crossed the glass, 0 to 1.
  final double glint;

  /// Whether the glass is see-through.
  final bool looking;

  /// How dark the glass still is, 1 to 0.
  final double dark;

  /// How far the lens has grown to the whole screen, 0 to 1.
  final double grown;

  /// The rim's width over the lens's radius, at first and at the end.
  static const double _rim = 0.22;
  static const double _rimGrown = 0.03;

  static final Path _mark = manoWordmarkM();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = Offset.zero & size;
    final white = Paint()..color = Colors.white;
    canvas
      ..save()
      ..clipRect(screen);

    // A skipped arrival catches up as the lens grows.
    final hole = _Lens(
      view.project(_Lens.inDoor),
      looking
          ? _Lens.at(size, grown).radius * math.max(lens, grown)
          : _Lens.inDoorRadius * view.scale * lens,
    );
    final circle = Rect.fromCircle(center: hole.centre, radius: hole.radius);

    if (looking) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(screen)
          ..addOval(circle),
      );
    }
    canvas
      ..drawRect(screen, Paint()..color = flame)
      ..save();
    view.apply(canvas);
    canvas
      ..drawPath(_mark, white)
      ..restore()
      ..restore();

    if (hole.radius > 0) _paintGlass(canvas, screen, hole, circle);
  }

  void _paintGlass(Canvas canvas, Rect screen, _Lens hole, Rect circle) {
    canvas
      ..save()
      ..clipRect(screen)
      ..drawOval(
        circle,
        Paint()
          ..shader = RadialGradient(
            colors: [
              ManoPalette.light.ink.withValues(alpha: looking ? dark : 1),
              ManoPalette.light.ink.withValues(alpha: looking ? dark : 1),
              // The glass stays darker at its rim, until it is the screen.
              ManoPalette.light.ink.withValues(
                alpha: looking ? math.max(dark, 0.5 * (1 - grown)) : 1,
              ),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(circle),
      );

    if (glint > 0 && glint < 1) {
      final x = circle.left + circle.width * (glint * 1.8 - 0.4);
      canvas
        ..save()
        ..clipPath(Path()..addOval(circle))
        ..drawPath(
          Path()..addPolygon([
            Offset(x, circle.top),
            Offset(x + hole.radius * 0.45, circle.top),
            Offset(x - hole.radius * 0.35, circle.bottom),
            Offset(x - hole.radius * 0.8, circle.bottom),
          ], true),
          Paint()..color = Colors.white.withValues(alpha: 0.5),
        )
        ..restore();
    }

    final rim = hole.radius * (_rim + (_rimGrown - _rim) * grown);
    canvas
      ..drawCircle(
        hole.centre,
        hole.radius + rim / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rim
          ..color = ManoPalette.light.clay,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PeepholePainter old) =>
      old.view != view ||
      old.flame != flame ||
      old.lens != lens ||
      old.glint != glint ||
      old.looking != looking ||
      old.dark != dark ||
      old.grown != grown;
}
