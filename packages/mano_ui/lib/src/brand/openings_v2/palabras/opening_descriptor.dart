import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';

/// The second line of the lockup, centred with its top at [top] of the screen.
class OpeningDescriptor extends StatelessWidget {
  const OpeningDescriptor({
    required this.text,
    required this.arrival,
    required this.top,
    this.plate,
    super.key,
  });

  /// Such as "Profesionales"; null draws nothing.
  final String? text;

  /// How far through arriving it is, 0 to 1.
  final double arrival;

  final double Function(Size screen) top;

  /// Painted behind the text, for a scene with something under it.
  final Color? plate;

  /// How far below its place it starts.
  static const double _rise = 8;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null || arrival <= 0) return const SizedBox.shrink();
    final arrived = ManoMotion.entrance.transform(arrival);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.biggest.isEmpty
          ? const SizedBox.shrink()
          : Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: top(constraints.biggest) + (1 - arrived) * _rise,
                  child: Opacity(
                    opacity: arrived,
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      // Part of the lockup, so it scales with the logo, not the text setting.
                      textScaler: TextScaler.noScaling,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        backgroundColor: plate,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
