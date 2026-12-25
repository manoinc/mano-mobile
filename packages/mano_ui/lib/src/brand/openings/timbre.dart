import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/mano_motion.dart';
import 'timbre/timbre_rings.dart';

/// Splash direction "El timbre" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningTimbre extends StatefulWidget {
  const ManoOpeningTimbre({
    required this.child,
    this.animate = true,
    this.ready = true,
    this.descriptor,
    this.onFirstFrame,
    super.key,
  });

  final Widget child;
  final bool animate;
  final bool ready;
  final String? descriptor;
  final VoidCallback? onFirstFrame;

  @override
  State<ManoOpeningTimbre> createState() => _ManoOpeningTimbreState();
}

class _ManoOpeningTimbreState extends State<ManoOpeningTimbre>
    with TickerProviderStateMixin {
  // Beats, in ms: hold, first ring, and the second ring overlapping its end.
  static const int _arriveMs = 520;
  static const int _leaveMs = 580;
  static const double _holdUntil = 120;
  static const double _secondRingAt = 420;

  /// The app's size when the second ring starts to open.
  static const double _childFrom = 0.94;

  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _arriveMs),
  );
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _leaveMs),
  );

  /// Decided once: the app flips `animate` off mid-flight.
  late final bool _animate = widget.animate;

  /// Reduced motion: a still mark and a fade.
  bool _still = false;

  bool _skipped = false;

  /// Whether the first ring has tapped the hand.
  bool _rang = false;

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
      _arrive
        ..addListener(_onArrive)
        ..forward();
    }
  }

  double get _arriveNow => _arrive.value * _arriveMs;

  void _onArrive() {
    if (!_rang && !_skipped && _arriveNow >= _holdUntil) {
      _rang = true;
      HapticFeedback.lightImpact();
    }
    _leaveIfReady();
  }

  void _leaveIfReady() {
    if (!mounted || !widget.ready || !_leave.isDismissed) return;
    if (_arriveNow < _secondRingAt && !_skipped) return;
    if (!_animate) {
      _leave.value = 1;
      return;
    }
    if (!_still) HapticFeedback.lightImpact();
    _leave.forward();
  }

  void _skip() {
    _skipped = true;
    _leaveIfReady();
  }

  @override
  void didUpdateWidget(ManoOpeningTimbre old) {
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
      value: _statusBar(over: theme.brightness),
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: AnimatedBuilder(
          animation: Listenable.merge([_arrive, _leave]),
          child: RepaintBoundary(child: widget.child),
          builder: (context, child) => Stack(
            fit: StackFit.expand,
            children: [
              Transform.scale(
                scale: _still
                    ? 1
                    : _childFrom +
                          (1 - _childFrom) *
                              ManoMotion.travel.transform(_leave.value),
                child: child,
              ),
              if (!_leave.isCompleted) _splash(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _splash() {
    final descriptor = widget.descriptor;

    return BlockSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _skip,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // White icons, whatever the theme: the ground is flame.
          value: _statusBar(over: Brightness.dark),
          child: Opacity(
            opacity: _still ? 1 - _leave.value : 1,
            child: TimbreRings(
              ring: _beat(_arriveNow, _holdUntil, _arriveMs.toDouble()),
              reveal: _still ? 0 : _leave.value,
              // Profesionales answers the bell, so its rings come in.
              inward: descriptor != null,
              descriptor: descriptor,
            ),
          ),
        ),
      ),
    );
  }
}

/// Status bar icons that read on a ground of [over] brightness.
SystemUiOverlayStyle _statusBar({required Brightness over}) =>
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // iOS names the bar's ground, Android its icons.
      statusBarBrightness: over,
      statusBarIconBrightness: over == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    );

/// How far [ms] has moved through the beat [from]..[to], clamped.
double _beat(double ms, double from, double to) =>
    ((ms - from) / (to - from)).clamp(0.0, 1.0);
