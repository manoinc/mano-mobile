import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_lockup.dart';

/// The second line, such as "Profesionales", under the `m` and clear of the jaws.
class LlaveInglesaDescriptor extends StatelessWidget {
  const LlaveInglesaDescriptor(
    this.text, {
    required this.arrival,
    required this.gone,
    required this.zoom,
    super.key,
  });

  final String text;

  /// How far through arriving it is, 0 to 1.
  final double arrival;

  /// How far through leaving it is, 0 to 1.
  final double gone;

  /// How much bigger than its launch size the `m` is.
  final double zoom;

  /// How far below its place it starts.
  static const double _rise = 8;

  @override
  Widget build(BuildContext context) {
    final arrived = ManoMotion.entrance.transform(arrival);
    final below =
        ManoLockup.preferredOpeningHeight / 2 * zoom +
        ManoSpacing.xl +
        (1 - arrived) * _rise;

    return Center(
      child: Transform.translate(
        offset: Offset(0, below),
        child: FractionalTranslation(
          translation: const Offset(0, 0.5),
          child: Opacity(
            opacity: arrived * (1 - gone),
            child: Text(
              text,
              maxLines: 1,
              // Part of the lockup, so it scales with the logo, not the text setting.
              textScaler: TextScaler.noScaling,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
