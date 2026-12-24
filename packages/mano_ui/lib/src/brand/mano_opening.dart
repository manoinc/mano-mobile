import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/mano_motion.dart';
import 'mano_doorway.dart';

/// The app opening: the `m` the phone was already showing, the rest of the
/// word, then through the `m`'s door into [child].
///
/// [child] is built underneath from the first frame and is never remounted. The
/// design and the directions not taken: `docs/design/splash-directions.md`.
class ManoOpening extends StatefulWidget {
  const ManoOpening({
    required this.child,
    this.animate = true,
    this.ready = true,
    this.descriptor,
    this.onFirstFrame,
    super.key,
  });

  /// The app.
  final Widget child;

  /// False goes straight to [child], for anything but a cold start.
  final bool animate;

  /// Whether [child] is worth showing yet; until then the finished word holds.
  final bool ready;

  /// A second line under the word, such as "Profesionales".
  final String? descriptor;

  /// Fired once the first frame is painted: the moment to drop the native splash.
  final VoidCallback? onFirstFrame;

  @override
  State<ManoOpening> createState() => _ManoOpeningState();
}

class _ManoOpeningState extends State<ManoOpening>
    with TickerProviderStateMixin {
  /// How much of the opening is spent before the door moves.
  static const double _arriveShare = 0.62;

  // Beats, as fractions of the arrival.
  static const double _holdUntil = 0.16;
  static const double _lettersUntil = 0.8;
  static const double _descriptorFrom = 0.55;
  static const double _descriptorUntil = 0.95;

  /// The app's size when the door starts to open.
  static const double _childFrom = 0.94;

  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: ManoMotion.opening * _arriveShare,
  );
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: ManoMotion.opening * (1 - _arriveShare),
  );

  /// Decided once: the app flips [ManoOpening.animate] off mid-flight.
  late final bool _animate = widget.animate;

  /// Reduced motion: a still word and a fade, no camera.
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
        View.of(
          context,
        ).platformDispatcher.accessibilityFeatures.reduceMotion;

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
  void didUpdateWidget(ManoOpening old) {
    super.didUpdateWidget(old);
    _openIfReady();
  }

  @override
  void dispose() {
    _arrive.dispose();
    _open.dispose();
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
          animation: Listenable.merge([_arrive, _open]),
          child: RepaintBoundary(child: widget.child),
          builder: (context, child) {
            final camera = _still ? 0.0 : _open.value;
            final settled = _still ? 1.0 : ManoMotion.travel.transform(camera);

            return Stack(
              fit: StackFit.expand,
              children: [
                Transform.scale(
                  scale: _childFrom + (1 - _childFrom) * settled,
                  child: child,
                ),
                if (!_open.isCompleted) _doorway(camera),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _doorway(double camera) {
    final arrival = _arrive.value;

    return BlockSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _skip,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // White icons, whatever the theme: the ground is flame.
          value: _statusBar(over: Brightness.dark),
          child: Opacity(
            opacity: _still ? 1 - _open.value : 1,
            child: ManoDoorway(
              letters: _span(arrival, _holdUntil, _lettersUntil),
              open: camera,
              descriptor: widget.descriptor,
              descriptorArrival: ManoMotion.entrance.transform(
                _span(arrival, _descriptorFrom, _descriptorUntil),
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

/// How far [value] has moved through the window [from]..[to], clamped.
double _span(double value, double from, double to) =>
    ((value - from) / (to - from)).clamp(0.0, 1.0);
