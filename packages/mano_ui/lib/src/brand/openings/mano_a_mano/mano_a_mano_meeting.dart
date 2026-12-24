import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../mano_wordmark.dart';

/// A white `m` and a clay one that meet and become the word; the opening owns the clock.
class ManoAManoMeeting extends StatelessWidget {
  const ManoAManoMeeting({
    required this.approach,
    required this.join,
    required this.letters,
    required this.clayOnTop,
    this.descriptor,
    this.descriptorArrival = 0,
    super.key,
  });

  /// How close the two marks have come to standing side by side, 0 to 1.
  final double approach;

  /// How far they have closed into one, 0 to 1.
  final double join;

  /// How much of the word has arrived, 0 to 1.
  final double letters;

  /// Which mark covers the other as they join.
  final bool clayOnTop;

  final String? descriptor;
  final double descriptorArrival;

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
          final screen = constraints.biggest;
          final camera = DoorCamera(screen: screen, letters: letters, open: 0);

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MeetingPainter(
                    camera: camera,
                    approach: approach,
                    join: join,
                    clayOnTop: clayOnTop,
                    ground: context.palette.flame,
                    clay: context.palette.clay,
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
                    opacity: descriptorArrival,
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

/// How far each mark stands from where the single `m` rests.
({double white, double clay}) meetingOffsets({
  required double screenWidth,
  required double markWidth,
  required double approach,
  required double join,
}) {
  // Side by side, with a narrow gap between them.
  final apart = markWidth * 0.56;
  final outside = screenWidth / 2 + markWidth;
  final near = ManoMotion.entrance.transform(approach);
  final closed = 1 - ManoMotion.travel.transform(join);
  return (
    white: -apart * near * closed,
    clay: (outside + (apart - outside) * near) * closed,
  );
}

class _MeetingPainter extends CustomPainter {
  _MeetingPainter({
    required this.camera,
    required this.approach,
    required this.join,
    required this.clayOnTop,
    required this.ground,
    required this.clay,
  });

  final DoorCamera camera;
  final double approach;
  final double join;
  final bool clayOnTop;
  final Color ground;
  final Color clay;

  /// The clay on top has turned white by here, so the word is never two colours.
  static const double _whiteBy = 0.4;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final offsets = meetingOffsets(
      screenWidth: size.width,
      markWidth: kManoWordmarkGlyphExtents.first.$2 * camera.scale,
      approach: approach,
      join: join,
    );
    final clayLeft = clayOnTop
        ? 1 - (camera.letters / _whiteBy).clamp(0.0, 1.0)
        : (join < 1 ? 1.0 : 0.0);

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = ground)
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.scale);

    void white() => _mark(canvas, offsets.white, Colors.white);
    void brown() {
      if (clayLeft > 0) {
        _mark(canvas, offsets.clay, clay.withValues(alpha: clayLeft));
      }
    }

    if (clayOnTop) {
      white();
      brown();
    } else {
      brown();
      white();
    }

    for (var i = 1; i < kManoWordmarkGlyphs.length; i++) {
      ManoWordmark.paintGlyph(
        canvas,
        i,
        ManoWordmark.glyphProgress(i, camera.letters),
        Colors.white,
      );
    }
    canvas.restore();
  }

  void _mark(Canvas canvas, double offset, Color color) {
    canvas
      ..save()
      ..translate(offset / camera.scale, 0);
    ManoWordmark.paintGlyph(canvas, 0, 1, color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MeetingPainter old) =>
      old.camera.screen != camera.screen ||
      old.camera.letters != camera.letters ||
      old.approach != approach ||
      old.join != join ||
      old.clayOnTop != clayOnTop ||
      old.ground != ground ||
      old.clay != clay;
}
