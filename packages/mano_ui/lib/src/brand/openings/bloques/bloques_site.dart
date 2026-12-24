import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../cortina/opening_stage.dart';

/// The word going up block by block on a clay line, [ms] into the build.
class BloquesSite extends StatelessWidget {
  const BloquesSite({required this.ms, this.descriptor, super.key});

  final double ms;
  final String? descriptor;

  static const double _doorOutFrom = 120;
  static const double _doorOut = 175;
  static const double _doorSeated = 260;
  static const double _wordStands = 900;
  static const double _letterGap = 90;
  static const double _lineClears = 1000;
  static const double _lineDropsFrom = 760;

  /// The line's thickness, and how far under the letters it runs.
  static const double _line = 3;
  static const double _lineGap = 2;

  /// How far out of the arch the door is, 0 to 1.
  double get _doorAway => ms < _doorOut
      ? ManoMotion.entrance.transform(span(ms, _doorOutFrom, _doorOut))
      : 1 - ManoMotion.entrance.transform(span(ms, _doorOut, _doorSeated));

  /// How far letter [index] has come down, 0 to 1; the last lands with the word.
  double _landed(int index) {
    final from = _doorSeated + (index - 1) * _letterGap;
    final last = _doorSeated + (kManoWordmarkGlyphs.length - 2) * _letterGap;
    return ManoMotion.entrance.transform(
      span(ms, from, from + _wordStands - last),
    );
  }

  /// How much of the word the line runs under, 0 to 1.
  double get _lineRun {
    final (_, m) = kManoWordmarkGlyphExtents.first;
    final underM = m / kManoWordmarkSize.width;
    final started = ManoMotion.entrance.transform(
      span(ms, _doorOutFrom, _doorSeated),
    );
    final finished = ManoMotion.entrance.transform(
      span(ms, _doorSeated, _wordStands),
    );
    return underM * started + (1 - underM) * finished;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final camera = DoorCamera(
        screen: constraints.biggest,
        letters: span(ms, _doorSeated, _wordStands),
        open: 0,
      );
      final word = camera.project(Offset.zero & kManoWordmarkSize);

      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BlocksPainter(
                camera: camera,
                ground: context.palette.flame,
                doorAway: _doorAway,
                landed: [
                  for (var i = 1; i < kManoWordmarkGlyphs.length; i++)
                    _landed(i),
                ],
              ),
            ),
          ),
          if (!constraints.biggest.isEmpty)
            Positioned(
              left: word.left,
              top: word.bottom + _lineGap,
              width: word.width,
              child: _baseline(context),
            ),
        ],
      );
    },
  );

  Widget _baseline(BuildContext context) {
    final descriptor = this.descriptor;
    final rule = FractionallySizedBox(
      widthFactor: _lineRun,
      child: Container(height: _line, color: context.palette.clay),
    );

    // The requester's line was only scaffolding.
    if (descriptor == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Opacity(
          opacity: 1 - span(ms, _wordStands, _lineClears),
          child: rule,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The line drops and uncovers the text, which stays where it is.
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: ManoMotion.entrance.transform(
              span(ms, _lineDropsFrom, _lineClears),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                top: ManoSpacing.md - _lineGap,
                bottom: ManoSpacing.sm,
              ),
              child: Text(
                descriptor,
                // Part of the lockup, so it scales with the logo, not the text setting.
                textScaler: TextScaler.noScaling,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
        rule,
      ],
    );
  }
}

class _BlocksPainter extends CustomPainter {
  _BlocksPainter({
    required this.camera,
    required this.ground,
    required this.doorAway,
    required this.landed,
  });

  final DoorCamera camera;
  final Color ground;
  final double doorAway;

  /// How far each letter after the `m` has come down, 0 to 1.
  final List<double> landed;

  /// How far the door sinks and the letters fall, in wordmark units.
  static const double _doorDrop = 60;
  static const double _letterDrop = 150;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    if (size.isEmpty) return;

    canvas
      ..save()
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.scale);

    if (doorAway <= 0) {
      _block(canvas, manoWordmarkM(), 1);
    } else {
      final arch = Path.combine(
        PathOperation.difference,
        manoWordmarkM(),
        manoWordmarkDoor(),
      );
      _block(canvas, arch, 1);
      _block(canvas, manoWordmarkDoor(), 1 - doorAway, dy: _doorDrop);
    }
    for (final (i, t) in landed.indexed) {
      _block(canvas, kManoWordmarkGlyphs[i + 1](), t, dy: -_letterDrop);
    }

    canvas.restore();
  }

  /// [path] in white, [t] of the way back from [dy] away.
  static void _block(Canvas canvas, Path path, double t, {double dy = 0}) {
    if (t <= 0) return;
    canvas.drawPath(
      path.shift(Offset(0, (1 - t) * dy)),
      Paint()..color = Colors.white.withValues(alpha: t),
    );
  }

  @override
  bool shouldRepaint(_BlocksPainter old) =>
      old.camera.screen != camera.screen ||
      old.camera.letters != camera.letters ||
      old.ground != ground ||
      old.doorAway != doorAway ||
      !listEquals(old.landed, landed);
}
