import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/mano_motion.dart';
import 'baldosas/baldosas_floor.dart';

/// Splash direction "Baldosas" (docs/design/splash-directions.md); same contract as `ManoOpening`.
class ManoOpeningBaldosas extends StatefulWidget {
  const ManoOpeningBaldosas({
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
  State<ManoOpeningBaldosas> createState() => _ManoOpeningBaldosasState();
}

class _ManoOpeningBaldosasState extends State<ManoOpeningBaldosas>
    with TickerProviderStateMixin {
  // Beats, in ms: hold, letters, a short rest, then the wave.
  static const int _arriveMs = 600;
  static const int _leaveMs = 700;
  static const double _holdUntil = 150;
  static const double _lettersUntil = 550;
  static const double _descriptorFrom = 350;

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
  void didUpdateWidget(ManoOpeningBaldosas old) {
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
              // Never scaled: each tile has to show its own piece of the app.
              ?child,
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
            opacity: _still ? 1 - _leave.value : 1,
            child: BaldosasFloor(
              letters: _beat(now, _holdUntil, _lettersUntil),
              wave: _still ? 0 : _leave.value,
              fromBottom: descriptor != null,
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
