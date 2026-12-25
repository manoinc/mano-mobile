import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../puerta_abierta/door_leaf.dart';
import '../puerta_casa/mark_view.dart';

/// The wedge of light a door lets out, from a slit to the whole screen.
@immutable
class LightBeam {
  const LightBeam({required this.ajar, required this.flung});

  /// How far the door has cracked open, 0 to 1.
  final double ajar;

  /// How far it has been thrown open after that, 0 to 1.
  final double flung;

  static final Path door = manoWordmarkDoor();
  static final Rect _bounds = door.getBounds();

  static const double _crack = math.pi * 0.24;
  static const double _wideOpen = math.pi * 0.6;

  /// Where the beam's sides point when ajar, in radians either side of down.
  static const double _ajarLeft = -0.02;
  static const double _ajarRight = 0.42;

  /// Just past straight up, so the two sides meet and leave nothing.
  static const double _around = math.pi + 0.1;

  /// How far inside the door the light starts, so the two overlap.
  static const double _inside = 6;

  /// The angle the door has swung by.
  double get swing => _lerp(_crack * ajar, _wideOpen, flung);

  static DoorLeaf leaf(Color knob) => DoorLeaf(
    shape: door,
    bounds: _bounds,
    color: Colors.white,
    knobColor: knob,
  );

  /// The light on the floor, on screen; [spill] widens it by that many radians.
  Path on(MarkView view, Size screen, {double spill = 0}) {
    if (ajar <= 0 && flung <= 0) return Path();
    final free = leaf(Colors.white).project(_bounds.bottomRight, swing).dx;
    final left = view.project(
      Offset(free.clamp(_bounds.left, _bounds.right), _bounds.bottom - _inside),
    );
    final right = view.project(_bounds.bottomRight - const Offset(0, _inside));
    final middle = Offset.lerp(left, right, 0.5)!;
    final leftFrom = Offset.lerp(left, middle, flung)!;
    final rightFrom = Offset.lerp(right, middle, flung)!;
    final reach = (screen.width + screen.height) * 2;

    final from = _lerp(_ajarLeft * ajar, _around, flung) + spill;
    final until = _lerp(_ajarRight * ajar, _around, flung) + spill;
    final steps = math.max(2, ((from + until) / 0.2).ceil());

    return Path()..addPolygon([
      leftFrom,
      for (var i = 0; i <= steps; i++)
        () {
          final angle = _lerp(-from, until, i / steps);
          return (angle < 0 ? leftFrom : rightFrom) +
              Offset(math.sin(angle), math.cos(angle)) * reach;
        }(),
      rightFrom,
    ], true);
  }

  @override
  bool operator ==(Object other) =>
      other is LightBeam && other.ajar == ajar && other.flung == flung;

  @override
  int get hashCode => Object.hash(ajar, flung);
}

/// Flame and the `m`, with light spilling from its door and becoming the app.
class LightPainter extends CustomPainter {
  LightPainter({
    required this.view,
    required this.flame,
    required this.beam,
    required this.clearing,
  });

  final MarkView view;
  final Color flame;
  final LightBeam beam;

  /// How much of the light has given way to the app, 0 to 1.
  final double clearing;

  /// The soft edge: a wider, fainter wedge under the bright one.
  static const double _spill = 0.09;
  static const double _spillAlpha = 0.35;

  /// When the door's leaf starts to dissolve, and over how much of the beam.
  static const double _leafFrom = 0.3;
  static const double _leafFade = 0.35;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = Offset.zero & size;
    final opening = beam.flung > 0;
    final lit = beam.ajar > 0 || opening;
    final wedge = beam.on(view, size);
    final light = _light(size);

    canvas
      ..save()
      ..clipRect(screen);
    // A layer, so the light can cut one clean hole through all of it.
    if (opening) canvas.saveLayer(screen, Paint());
    canvas.drawRect(screen, Paint()..color = flame);
    if (lit) {
      canvas.drawPath(
        beam.on(view, size, spill: _spill * math.max(beam.ajar, beam.flung)),
        Paint()
          ..shader = light
          ..color = ManoColors.scrim.withValues(alpha: _spillAlpha),
      );
    }
    _onMark(canvas, (canvas) {
      canvas.drawPath(markArch, Paint()..color = Colors.white);
    });

    if (opening) {
      final hole = Paint()..blendMode = BlendMode.clear;
      canvas.drawPath(wedge, hole);
      _onMark(canvas, (canvas) => canvas.drawPath(LightBeam.door, hole));
      canvas.restore();
    }

    if (lit && clearing < 1) {
      final glow = Paint()
        ..shader = light
        ..color = ManoColors.scrim.withValues(alpha: 1 - clearing);
      final doorway = LightBeam.door.transform(
        (Matrix4.translationValues(
          view.origin.dx,
          view.origin.dy,
          0,
        )..scaleByDouble(view.scale, view.scale, 1, 1)).storage,
      );
      canvas.drawPath(Path.combine(PathOperation.union, wedge, doorway), glow);
    }

    // The leaf dissolves once the light is all around it.
    final leaf = 1 - ((beam.flung - _leafFrom) / _leafFade).clamp(0.0, 1.0);
    if (leaf > 0) {
      if (leaf < 1) {
        canvas.saveLayer(
          screen,
          Paint()..color = ManoColors.scrim.withValues(alpha: leaf),
        );
      }
      _onMark(canvas, (canvas) {
        LightBeam.leaf(flame).paint(canvas, beam.swing, knob: beam.ajar);
      });
      if (leaf < 1) canvas.restore();
    }
    canvas.restore();
  }

  void _onMark(Canvas canvas, void Function(Canvas canvas) draw) {
    canvas.save();
    view.apply(canvas);
    draw(canvas);
    canvas.restore();
  }

  /// Sand at the door, falling off to flame as far as the light has got.
  Shader _light(Size size) {
    // The sand that is the same in both modes; the palette's turns dark.
    final sand = ManoPalette.light.sand;
    final door = view.project(LightBeam._bounds.bottomCenter);
    final far = Color.lerp(flame, sand, _lerp(0.08, 1, beam.flung))!;
    return RadialGradient(
      colors: [sand, sand, Color.lerp(far, sand, 0.4)!, far],
      stops: const [0, 0.12, 0.55, 1],
    ).createShader(
      Rect.fromCircle(
        center: door,
        radius: math.max(
          1,
          (size.height - door.dy) * math.max(beam.ajar, beam.flung),
        ),
      ),
    );
  }

  @override
  bool shouldRepaint(LightPainter old) =>
      old.view != view ||
      old.flame != flame ||
      old.beam != beam ||
      old.clearing != clearing;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
