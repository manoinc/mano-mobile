import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/mano_motion.dart';

/// Draws a splash [arrived] of the way to its finished still and [left] of the
/// way out of it, both 0 to 1.
typedef OpeningScene = Widget Function(
  BuildContext context,
  double arrived,
  double left,
);

/// The clock behind a splash direction: hold, hand-off, skipping and reduced
/// motion, as `ManoOpening` does them. The direction only draws its [scene].
class OpeningStage extends StatefulWidget {
  const OpeningStage({
    required this.arrival,
    required this.departure,
    required this.scene,
    required this.child,
    required this.animate,
    required this.ready,
    this.descriptor,
    this.onFirstFrame,
    this.placeChild,
    super.key,
  });

  /// How long the splash takes to reach the still it can hold on.
  final Duration arrival;

  /// How long it takes to get out of the app's way.
  final Duration departure;

  final OpeningScene scene;

  /// The app.
  final Widget child;

  final bool animate;
  final bool ready;

  /// Only read out here; the [scene] draws it.
  final String? descriptor;

  final VoidCallback? onFirstFrame;

  /// Moves the app while the splash leaves; null keeps it still.
  final Widget Function(double left, Widget child)? placeChild;

  @override
  State<OpeningStage> createState() => _OpeningStageState();
}

class _OpeningStageState extends State<OpeningStage>
    with TickerProviderStateMixin {
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: widget.arrival,
  );
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: widget.departure,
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
      _leaveIfReady();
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
      _leave.duration = ManoMotion.openingReplay;
      _arrive.value = 1;
      _leaveIfReady();
    } else {
      _arrive.forward().whenComplete(_leaveIfReady);
    }
  }

  void _leaveIfReady() {
    if (!mounted || !widget.ready || !_leave.isDismissed) return;
    if (!_arrive.isCompleted && !_skipped) return;
    if (_animate) {
      _leave.forward();
    } else {
      _leave.value = 1;
    }
  }

  void _skip() {
    _skipped = true;
    _leaveIfReady();
  }

  @override
  void didUpdateWidget(OpeningStage old) {
    super.didUpdateWidget(old);
    _leaveIfReady();
  }

  @override
  void dispose() {
    _arrive.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: openingStatusBar(over: theme.brightness),
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: AnimatedBuilder(
          animation: Listenable.merge([_arrive, _leave]),
          child: RepaintBoundary(child: widget.child),
          builder: (context, child) => Stack(
            fit: StackFit.expand,
            children: [
              widget.placeChild?.call(_still ? 1 : _leave.value, child!) ??
                  child!,
              if (!_leave.isCompleted) _splash(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _splash(BuildContext context) => BlockSemantics(
    child: Semantics(
      label: ['Mano', ?widget.descriptor].join(' '),
      image: true,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _skip,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // White icons, whatever the theme: every splash starts on flame.
          value: openingStatusBar(over: Brightness.dark),
          child: Opacity(
            opacity: _still ? 1 - _leave.value : 1,
            child: widget.scene(
              context,
              _arrive.value,
              _still ? 0 : _leave.value,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Status bar icons that read on a ground of [over] brightness.
SystemUiOverlayStyle openingStatusBar({required Brightness over}) =>
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // iOS names the bar's ground, Android its icons.
      statusBarBrightness: over,
      statusBarIconBrightness: over == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    );

/// How far [value] has moved through the window [from]..[to], clamped.
double span(double value, double from, double to) =>
    ((value - from) / (to - from)).clamp(0.0, 1.0);
