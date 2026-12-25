import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../theme/mano_theme.dart';

/// The splash as an envelope: four flaps meeting in the middle that fold back over the edges.
class Envelope extends StatelessWidget {
  const Envelope({required this.open, required this.child, super.key});

  /// 0 is shut, 1 has every flap edge-on and out of sight.
  final double open;
  final Widget child;

  static const double _perspective = 0.0011;

  /// How dark a flap is by the time it is edge-on.
  static const double _shade = 0.45;

  @override
  Widget build(BuildContext context) {
    if (open <= 0) return child;
    return Stack(
      fit: StackFit.expand,
      children: [for (final side in AxisDirection.values) _flap(side)],
    );
  }

  Widget _flap(AxisDirection side) {
    final angle = open * math.pi / 2;
    final transform = Matrix4.identity()..setEntry(3, 2, _perspective);
    // Every free tip comes towards the viewer first.
    switch (side) {
      case AxisDirection.up:
        transform.rotateX(-angle);
      case AxisDirection.down:
        transform.rotateX(angle);
      case AxisDirection.left:
        transform.rotateY(angle);
      case AxisDirection.right:
        transform.rotateY(-angle);
    }
    return Transform(
      alignment: switch (side) {
        AxisDirection.up => Alignment.topCenter,
        AxisDirection.down => Alignment.bottomCenter,
        AxisDirection.left => Alignment.centerLeft,
        AxisDirection.right => Alignment.centerRight,
      },
      transform: transform,
      child: ClipPath(
        clipper: _Flap(side),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: ManoPalette.light.ink.withValues(alpha: _shade * open),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The quarter of the screen between one edge and the middle.
class _Flap extends CustomClipper<Path> {
  const _Flap(this.side);

  final AxisDirection side;

  @override
  Path getClip(Size size) {
    final screen = Offset.zero & size;
    final (from, to) = switch (side) {
      AxisDirection.up => (screen.topLeft, screen.topRight),
      AxisDirection.right => (screen.topRight, screen.bottomRight),
      AxisDirection.down => (screen.bottomRight, screen.bottomLeft),
      AxisDirection.left => (screen.bottomLeft, screen.topLeft),
    };
    return Path()..addPolygon([from, to, screen.center], true);
  }

  @override
  bool shouldReclip(_Flap old) => old.side != side;
}
