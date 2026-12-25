import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import 'through_door.dart';

/// "Profesionales" under a mark; draws nothing without a [text].
class MarkDescriptor extends StatelessWidget {
  const MarkDescriptor(
    this.text, {
    required this.arrival,
    this.leaving = 0,
    this.below = underMark,
    super.key,
  });

  final String? text;

  /// How far through arriving, and then leaving, it is, 0 to 1.
  final double arrival;
  final double leaving;

  /// The bottom of whatever it sits under.
  final double Function(Size screen) below;

  /// How far below its place it starts.
  static const double _rise = 8;

  static double underMark(Size screen) =>
      restingMark(screen).project(Offset.zero & kManoWordmarkSize).bottom;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null) return const SizedBox.shrink();
    final arrived = ManoMotion.entrance.transform(arrival);

    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        if (screen.isEmpty) return const SizedBox.shrink();
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: below(screen) + ManoSpacing.md + (1 - arrived) * _rise,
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
        );
      },
    );
  }
}
