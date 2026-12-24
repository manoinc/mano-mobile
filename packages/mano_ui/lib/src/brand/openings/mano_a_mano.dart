import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/mano_motion.dart';
import 'mano_a_mano/mano_a_mano_meeting.dart';

/// Splash direction "Mano a mano" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningManoAMano extends StatefulWidget {
  const ManoOpeningManoAMano({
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
  State<ManoOpeningManoAMano> createState() => _ManoOpeningManoAManoState();
}

class _ManoOpeningManoAManoState extends State<ManoOpeningManoAMano>
    with TickerProviderStateMixin {
  // Beats, in ms: approach, join, letters, then the fade.
  static const int _arriveMs = 950;
  static const int _leaveMs = 350;
  static const double _holdUntil = 60;
  static const double _approachUntil = 350;
  static const double _joinUntil = 550;
  static const double _descriptorFrom = 700;

  /// The app's size when the splash starts to fade.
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
    if (!_animate) {
      _leave.value = 1;
      return;
    }
    _leave.forward();
  }

  void _skip() {
    _skipped = true;
    _leaveIfReady();
  }

  @override
  void didUpdateWidget(ManoOpeningManoAMano old) {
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
                              ManoMotion.entrance.transform(_leave.value),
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
    final now = _arrive.value * _arriveMs;

    return BlockSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _skip,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // White icons, whatever the theme: the ground is flame.
          value: _statusBar(over: Brightness.dark),
          child: Opacity(
            opacity: 1 - _leave.value,
            child: ManoAManoMeeting(
              approach: _beat(now, _holdUntil, _approachUntil),
              join: _beat(now, _approachUntil, _joinUntil),
              letters: _beat(now, _joinUntil, _arriveMs.toDouble()),
              // For Profesionales, the hand that helps lands on top.
              clayOnTop: descriptor != null,
              descriptor: descriptor,
              descriptorArrival: ManoMotion.entrance.transform(
                _beat(now, _descriptorFrom, _arriveMs.toDouble()),
              ),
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
