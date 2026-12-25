import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';

/// Where the `m` stands on screen, in pixels per wordmark unit.
@immutable
class MarkView {
  const MarkView(this.scale, this.origin);

  /// Exactly where the phone's own launch screen draws it.
  factory MarkView.resting(Size screen) {
    final camera = DoorCamera(screen: screen, letters: 0, open: 0);
    return MarkView(camera.scale, camera.origin);
  }

  /// Puts [point] of the mark at the screen's centre.
  factory MarkView.framing(Size screen, Offset point, double scale) =>
      MarkView(scale, screen.center(Offset.zero) - point * scale);

  /// The `m` spanning [share] of the screen's width, with [point] centred.
  factory MarkView.spanning(Size screen, Offset point, double share) =>
      MarkView.framing(
        screen,
        point,
        screen.width * share / kManoWordmarkGlyphExtents.first.$2,
      );

  /// Close enough that [opening] is all there is.
  factory MarkView.through(Size screen, Rect opening) => MarkView.framing(
    screen,
    opening.center,
    math.max(screen.width / opening.width, screen.height / opening.height),
  );

  /// From [a] to [b] around one fixed point; geometric, so it feels like walking.
  factory MarkView.between(MarkView a, MarkView b, double t) {
    if (t <= 0 || a == b) return a;
    if (t >= 1) return b;
    if ((a.scale - b.scale).abs() < 1e-6) {
      return MarkView(a.scale, Offset.lerp(a.origin, b.origin, t)!);
    }
    final fixed =
        (a.origin * b.scale - b.origin * a.scale) / (b.scale - a.scale);
    final scale = a.scale * math.pow(b.scale / a.scale, t);
    return MarkView(scale, fixed - (fixed - a.origin) * (scale / a.scale));
  }

  final double scale;

  /// Where the mark's top-left corner lands on screen.
  final Offset origin;

  /// Moves [canvas] into the mark's own units.
  void apply(Canvas canvas) => canvas
    ..translate(origin.dx, origin.dy)
    ..scale(scale);

  Offset project(Offset point) => origin + point * scale;

  /// What of the mark's plane [screen] shows, in the mark's units.
  Rect visible(Size screen) => Rect.fromLTWH(
    -origin.dx / scale,
    -origin.dy / scale,
    screen.width / scale,
    screen.height / scale,
  );

  @override
  bool operator ==(Object other) =>
      other is MarkView && other.scale == scale && other.origin == origin;

  @override
  int get hashCode => Object.hash(scale, origin);
}

/// Draws the `m` from a [MarkView], with the second line under it.
class MarkScene extends StatelessWidget {
  const MarkScene({
    required this.view,
    required this.painter,
    this.descriptor,
    this.arrival = 0,
    this.leaving = 0,
    this.light,
    super.key,
  });

  final MarkView Function(Size screen) view;
  final CustomPainter Function(MarkView view) painter;

  /// A second line under the mark, such as "Profesionales".
  final String? descriptor;

  /// How far through arriving, and then leaving, [descriptor] is.
  final double arrival;
  final double leaving;

  /// Where the ground is pale, so [descriptor] turns flame there.
  final Path Function(MarkView view, Size screen)? light;

  /// How far below its place the descriptor starts.
  static const double _rise = 8;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final screen = constraints.biggest;
      // Flutter's first frame can arrive before the surface has a size.
      if (screen.isEmpty) return const SizedBox.shrink();
      final view = this.view(screen);

      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: painter(view)),
          if (descriptor != null) ...[
            _line(context, view, Colors.white),
            if (light != null)
              ClipPath(
                clipper: _Within(light!(view, screen)),
                child: _line(context, view, context.palette.flame),
              ),
          ],
        ],
      );
    },
  );

  Widget _line(BuildContext context, MarkView view, Color color) => Stack(
    children: [
      Positioned(
        left: 0,
        right: 0,
        top:
            view.project(Offset(0, kManoWordmarkSize.height)).dy +
            ManoSpacing.md +
            (1 - arrival) * _rise,
        child: Opacity(
          opacity: arrival * (1 - leaving),
          child: Text(
            descriptor!,
            textAlign: TextAlign.center,
            // Part of the lockup, so it scales with the logo, not the text setting.
            textScaler: TextScaler.noScaling,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: color),
          ),
        ),
      ),
    ],
  );
}

class _Within extends CustomClipper<Path> {
  const _Within(this.path);

  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(_Within old) => old.path != path;
}

/// The app coming up to full size as the camera reaches it, [t] of the way.
Widget settleApp(double t, Widget child) =>
    Transform.scale(scale: 0.94 + 0.06 * t, child: child);

/// The `m` without its door: one outline, both legs.
final Path markArch = _firstContour(manoWordmarkM());

Path _firstContour(Path path) {
  final outline = path.computeMetrics().first;
  return outline.extractPath(0, outline.length)..close();
}
