import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';

/// "Profesionales" under the mark, wherever a scene has put it.
class SceneDescriptor extends StatelessWidget {
  const SceneDescriptor({
    required this.text,
    required this.arrival,
    required this.belowMiddle,
    this.leaving = 0,
    super.key,
  });

  final String text;

  /// How far through arriving and leaving it is, each 0 to 1.
  final double arrival;
  final double leaving;

  /// Its top, in pixels below the middle of the screen.
  final double belowMiddle;

  /// How far below its place it starts.
  static const double _rise = 8;

  @override
  Widget build(BuildContext context) {
    final arrived = ManoMotion.entrance.transform(arrival);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.biggest.isEmpty
          ? const SizedBox.shrink()
          : Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top:
                      constraints.maxHeight / 2 +
                      belowMiddle +
                      (1 - arrived) * _rise,
                  child: Opacity(
                    opacity: arrived * (1 - leaving),
                    child: Text(
                      text,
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
    );
  }
}
