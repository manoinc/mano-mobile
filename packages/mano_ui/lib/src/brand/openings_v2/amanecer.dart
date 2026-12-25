import 'package:flutter/material.dart';

import '../../theme/mano_motion.dart';
import '../../theme/mano_palette.dart';
import '../openings/arco/opening_stage.dart';
import 'amanecer/rooftops.dart';
import 'arcos_apilados/mark_descriptor.dart';
import 'arcos_apilados/outline.dart';
import 'arcos_apilados/through_door.dart';

/// Splash direction "Amanecer" (docs/design/splash-directions-v2.md); same contract as `ManoOpening`.
class ManoOpeningAmanecer extends StatelessWidget {
  const ManoOpeningAmanecer({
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

  @override
  Widget build(BuildContext context) => OpeningStage(
    animate: animate,
    ready: ready,
    descriptor: descriptor,
    onFirstFrame: onFirstFrame,
    arrive: const Duration(milliseconds: 800),
    open: const Duration(milliseconds: 480),
    scene: (clock) {
      final palette = context.palette;
      final set = ManoMotion.travel.transform(clock.arriving(40, 300));
      final rise = ManoMotion.entrance.transform(clock.arriving(280, 780));
      final leave = ManoMotion.exit.transform(clock.opening(0, 340));

      return LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          // Down with the `m`, up with the sun, then on out of the top.
          final sink = rise > 0 ? 1 - rise : set;

          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _SkyPainter(
                  palette: palette,
                  dawn: ManoMotion.entrance.transform(clock.arriving(180, 680)),
                  day: clock.opening(0, 200),
                  clear: clock.opening(180, 480),
                ),
              ),
              Transform.translate(
                offset: Offset(0, (sink * 0.62 - leave * 0.85) * height),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: _SunPainter(
                        flame: palette.flame,
                        lit: rise > 0,
                        whole: ManoMotion.travel.transform(
                          clock.opening(0, 260),
                        ),
                      ),
                    ),
                    MarkDescriptor(
                      rise > 0 ? descriptor : null,
                      arrival: clock.arriving(560, 800),
                    ),
                  ],
                ),
              ),
              CustomPaint(
                painter: RooftopsPainter(
                  near: palette.ink,
                  far: palette.clay,
                  windows: palette.sand,
                  rise: ManoMotion.entrance.transform(clock.arriving(20, 340)),
                  sink: ManoMotion.exit.transform(clock.opening(40, 380)),
                ),
              ),
            ],
          );
        },
      );
    },
    child: child,
  );
}

/// Flame, then sand from the horizon up, then the app.
class _SkyPainter extends CustomPainter {
  _SkyPainter({
    required this.palette,
    required this.dawn,
    required this.day,
    required this.clear,
  });

  final ManoPalette palette;

  /// How far up the light has climbed, 0 to 1.
  final double dawn;

  /// The last of the flame leaving the top of the sky, 0 to 1.
  final double day;

  /// How much of the app shows through, 0 to 1.
  final double clear;

  /// Where the light stops while the splash waits, so white status icons read.
  static const double _top = 0.06;

  /// How soft its edge is.
  static const double _glow = 0.26;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Offset.zero & size;
    if (size.isEmpty || clear >= 1) return;
    if (dawn <= 0 && day <= 0) {
      canvas.drawRect(sky, Paint()..color = palette.flame);
      return;
    }

    final edge = 1 - dawn * (1 - _top) - day * (_top + _glow);
    final colors = [palette.flame, palette.sand];
    canvas.drawRect(
      sky,
      Paint()
        // Fades the shader too: sand into a surface that is almost sand.
        ..color = Colors.black.withValues(alpha: 1 - clear)
        ..shader = LinearGradient(
          begin: Alignment(0, 2 * edge - 1),
          end: Alignment(0, 2 * (edge + _glow) - 1),
          colors: colors,
        ).createShader(sky),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.palette != palette ||
      old.dawn != dawn ||
      old.day != day ||
      old.clear != clear;
}

/// The white `m`, inside an arch of flame once the sun is [lit].
class _SunPainter extends CustomPainter {
  _SunPainter({required this.flame, required this.lit, required this.whole});

  final Color flame;
  final bool lit;

  /// From an arch standing on the horizon to a round sun, 0 to 1.
  final double whole;

  /// Half the arch's width, as a share of the screen's.
  static const double _radius = 0.31;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rest = restingMark(size);

    if (lit) {
      final radius = size.width * _radius;
      final centre = size.center(Offset.zero);
      final round = Rect.fromCircle(center: centre, radius: radius);
      // Legs long enough to stand behind the rooftops.
      final legs = (size.height * 0.45) * (1 - whole);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            round.left,
            round.top,
            round.right,
            round.bottom + legs,
          ),
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
          bottomLeft: Radius.circular(radius * whole),
          bottomRight: Radius.circular(radius * whole),
        ),
        Paint()..color = flame,
      );
    }

    final white = Paint()..color = Colors.white;
    canvas
      ..drawPath(MarkOutlines.arch.place(rest.origin, rest.scale).path, white)
      ..drawPath(MarkOutlines.door.place(rest.origin, rest.scale).path, white);
  }

  @override
  bool shouldRepaint(_SunPainter old) =>
      old.flame != flame || old.lit != lit || old.whole != whole;
}
