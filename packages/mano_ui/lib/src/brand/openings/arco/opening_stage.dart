import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/mano_motion.dart';

/// Where an opening is, so a scene can read its beats in milliseconds.
@immutable
class OpeningClock {
  const OpeningClock({required this.arrived, required this.opened});

  /// Milliseconds since the first frame, stopping when the arrival ends.
  final double arrived;

  /// Milliseconds since the app started to show.
  final double opened;

  /// How far through an arrival beat the clock is, 0 to 1.
  double arriving(int from, int until) => _span(arrived, from, until);

  /// How far through an opening beat the clock is, 0 to 1.
  double opening(int from, int until) => _span(opened, from, until);

  static double _span(double value, int from, int until) =>
      ((value - from) / (until - from)).clamp(0.0, 1.0);
}

/// The lifecycle behind a splash direction; [scene] only has to draw.
///
/// Same contract as `ManoOpening`: [child] is built from the first frame, the
/// arrival holds until [ready], a tap skips, reduced motion fades a still.
class OpeningStage extends StatefulWidget {
  const OpeningStage({
    required this.child,
    required this.animate,
    required this.ready,
    required this.arrive,
    required this.open,
    required this.scene,
    this.placeChild,
    this.descriptor,
    this.onFirstFrame,
    super.key,
  });

  final Widget child;
  final bool animate;
  final bool ready;
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  /// From the first frame to the still that waits for [ready].
  final Duration arrive;

  /// From that still to the app alone.
  final Duration open;

  /// What covers the app; flame at clock zero, clear when [open] is over.
  final Widget Function(OpeningClock clock) scene;

  /// Moves the app while it is revealed; must not change the tree's shape.
  final Widget Function(OpeningClock clock, Widget child)? placeChild;

  @override
  State<OpeningStage> createState() => _OpeningStageState();
}

class _OpeningStageState extends State<OpeningStage>
    with TickerProviderStateMixin {
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: widget.arrive,
  );
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: widget.open,
  );

  /// Decided once: the app flips [OpeningStage.animate] off mid-flight.
  late final bool _animate = widget.animate;

  /// Reduced motion: the finished still and a fade.
  bool _still = false;

  bool _skipped = false;

  @override
  void initState() {
    super.initState();
    if (!_animate) {
      _arrive.value = 1;
      _openIfReady();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onFirstFrame?.call();
      if (_animate) _start();
    });
  }

  void _start() {
    // MediaQuery carries Android's setting; iOS only reports reduceMotion.
    _still =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

    if (_still) {
      _open.duration = ManoMotion.openingReplay;
      _arrive.value = 1;
      _openIfReady();
    } else {
      _arrive.forward().whenComplete(_openIfReady);
    }
  }

  void _openIfReady() {
    if (!mounted || !widget.ready || !_open.isDismissed) return;
    if (!_arrive.isCompleted && !_skipped) return;
    if (_animate) {
      _open.forward();
    } else {
      _open.value = 1;
    }
  }

  void _skip() {
    _skipped = true;
    _openIfReady();
  }

  @override
  void didUpdateWidget(OpeningStage old) {
    super.didUpdateWidget(old);
    _openIfReady();
  }

  @override
  void dispose() {
    _arrive.dispose();
    _open.dispose();
    super.dispose();
  }

  OpeningClock _clock({required double opened}) => OpeningClock(
    arrived: _arrive.value * widget.arrive.inMilliseconds,
    opened: opened * widget.open.inMilliseconds,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeChild = widget.placeChild ?? (_, child) => child;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarOver(theme.brightness),
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: AnimatedBuilder(
          animation: Listenable.merge([_arrive, _open]),
          child: RepaintBoundary(child: widget.child),
          builder: (context, child) => Stack(
            fit: StackFit.expand,
            children: [
              placeChild(_clock(opened: _still ? 1 : _open.value), child!),
              if (!_open.isCompleted) _cover(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cover() => BlockSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _skip,
      child: Semantics(
        label: ['Mano', ?widget.descriptor].join(' '),
        image: true,
        excludeSemantics: true,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // White icons, whatever the theme: every opening starts on flame.
          value: statusBarOver(Brightness.dark),
          child: Opacity(
            opacity: _still ? 1 - _open.value : 1,
            child: widget.scene(_clock(opened: _still ? 0 : _open.value)),
          ),
        ),
      ),
    ),
  );
}

/// Status bar icons that read on a ground of [ground] brightness.
SystemUiOverlayStyle statusBarOver(Brightness ground) => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  // iOS names the bar's ground, Android its icons.
  statusBarBrightness: ground,
  statusBarIconBrightness: ground == Brightness.dark
      ? Brightness.light
      : Brightness.dark,
);
