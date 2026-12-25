import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

/// The constructor every splash direction shares.
typedef OpeningBuilder = Widget Function({
  required Widget child,
  bool animate,
  bool ready,
  String? descriptor,
  VoidCallback? onFirstFrame,
});

/// The test screen, in logical pixels.
const Size kScreen = Size(400, 800);

/// Inside the resting `m`'s left leg, and in the ground beside it.
const Offset kLeg = Offset(359.5 - 200, 415);
const Offset kGround = Offset(30, 400);

/// Points inside the finished word, once it has centred itself.
abstract final class OpeningPoints {
  /// The left leg of the `m`.
  static Offset get restingM => _inWord(50, 200);

  /// The left stem of the `n`.
  static Offset get restingN => _inWord(850, 60);

  static Offset _inWord(double x, double y) =>
      kScreen.center(Offset.zero) +
      (Offset(x, y) - kManoWordmarkSize.center(Offset.zero)) *
          (ManoLockup.openingHeightFor(kScreen.width) /
              kManoWordmarkSize.height);
}

/// A colour no direction draws, so a pixel of it can only be the app.
const Color kApp = Color(0xFF00C853);

const Key _capture = Key('capture');
const Duration _frame = Duration(milliseconds: 16);

void useScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = kScreen
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget host(
  OpeningBuilder build, {
  bool animate = true,
  bool ready = true,
  bool disableAnimations = false,
  bool dark = false,
  String? descriptor,
  VoidCallback? onFirstFrame,
  Widget child = const ColoredBox(color: kApp, child: SizedBox.expand()),
}) => RepaintBoundary(
  key: _capture,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: dark ? ManoTheme.dark() : ManoTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: build(
        animate: animate,
        ready: ready,
        descriptor: descriptor,
        onFirstFrame: onFirstFrame,
        child: child,
      ),
    ),
  ),
);

/// What is on screen at [points], read from the rendered frame.
Future<List<Color>> pixels(WidgetTester tester, List<Offset> points) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capture),
  );
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    image.dispose();
    return bytes!;
  });
  return [
    for (final point in points)
      () {
        final at =
            (point.dy.floor() * kScreen.width.toInt() + point.dx.floor()) * 4;
        return Color.fromARGB(
          data!.getUint8(at + 3),
          data.getUint8(at),
          data.getUint8(at + 1),
          data.getUint8(at + 2),
        );
      }(),
  ];
}

Future<Color> pixel(WidgetTester tester, Offset point) async =>
    (await pixels(tester, [point])).single;

/// Starts the clock, then moves it to [elapsed].
Future<void> playTo(WidgetTester tester, Duration elapsed) async {
  await tester.pump();
  await tester.pump(elapsed);
}

/// Plays the whole [arrive], then [opened] of the app's half.
Future<void> playOpen(
  WidgetTester tester,
  Duration arrive,
  Duration opened,
) async {
  // A controller completes just after its duration, and the next one starts on a frame of its own.
  await playTo(tester, arrive + _frame);
  await tester.pump();
  await tester.pump(opened);
}

/// What every direction promises, whatever it draws.
void openingContract(
  OpeningBuilder build, {
  required Duration arrive,
  required Duration open,
}) {
  group('contract', () {
    for (final descriptor in [null, 'Profesionales']) {
      testWidgets('starts as the native still, fired once ($descriptor)', (
        tester,
      ) async {
        useScreen(tester);
        var fired = 0;
        await tester.pumpWidget(
          host(build, descriptor: descriptor, onFirstFrame: () => fired++),
        );

        expect(fired, 1);
        expect(await pixels(tester, [kGround, kLeg]), [
          ManoColors.flame,
          Colors.white,
        ]);

        await tester.pumpAndSettle();
        expect(fired, 1);
      });
    }

    testWidgets('hands over to the same app after one opening', (tester) async {
      useScreen(tester);
      final app = _App();
      await tester.pumpWidget(host(build, child: app.widget));
      expect(app.inits, 1, reason: 'built behind the splash');

      await playOpen(tester, arrive, open - _frame);
      await tester.tapAt(kGround);
      expect(app.taps, 0, reason: 'still covered');

      await tester.pump(_frame * 3);
      await tester.pump();
      await tester.tapAt(kGround);
      expect(app.taps, 1);
      expect(app.inits, 1, reason: 'never remounted');
      expect(
        arrive + open,
        lessThanOrEqualTo(const Duration(milliseconds: 1600)),
      );
    });

    testWidgets('holds still until the app is ready', (tester) async {
      useScreen(tester);
      final app = _App();
      await tester.pumpWidget(host(build, ready: false, child: app.widget));
      await tester.pumpAndSettle();
      await tester.tapAt(kGround);
      expect(app.taps, 0);

      await tester.pumpWidget(host(build, child: app.widget));
      await tester.pumpAndSettle();
      await tester.tapAt(kGround);
      expect(app.taps, 1);
      expect(app.inits, 1);
    });

    testWidgets('a tap skips what is left of the arrival', (tester) async {
      useScreen(tester);
      final app = _App();
      await tester.pumpWidget(host(build, child: app.widget));
      await playTo(tester, const Duration(milliseconds: 50));
      await tester.tapAt(kGround);
      await tester.pump();
      await tester.pump(open);
      await tester.pump(_frame);

      await tester.tapAt(kGround);
      expect(app.taps, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('a tap before the app is ready is remembered', (tester) async {
      useScreen(tester);
      final app = _App();
      await tester.pumpWidget(host(build, ready: false, child: app.widget));
      await playTo(tester, const Duration(milliseconds: 50));
      await tester.tapAt(kGround);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(host(build, child: app.widget));
      await tester.pump();
      await tester.pump(open);
      await tester.pump(_frame);
      await tester.tapAt(kGround);
      expect(app.taps, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('reduced motion is a still and a short fade', (tester) async {
      useScreen(tester);
      final app = _App();
      await tester.pumpWidget(
        host(build, disableAnimations: true, child: app.widget),
      );
      await playTo(tester, ManoMotion.openingReplay ~/ 2);
      await tester.tapAt(kGround);
      expect(app.taps, 0);

      await tester.pump(ManoMotion.openingReplay ~/ 2 + _frame);
      await tester.pump();
      await tester.tapAt(kGround);
      expect(app.taps, 1);
      expect(app.inits, 1);
    });

    testWidgets('iOS Reduce Motion counts too', (tester) async {
      useScreen(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final app = _App();
      await tester.pumpWidget(host(build, child: app.widget));
      await playTo(tester, ManoMotion.openingReplay + _frame);
      await tester.pump();
      await tester.tapAt(kGround);
      expect(app.taps, 1);
    });

    testWidgets('animate: false is the app at once', (tester) async {
      useScreen(tester);
      await tester.pumpWidget(host(build, animate: false));
      await tester.pump();
      expect(await pixels(tester, [kGround, kLeg]), [kApp, kApp]);
    });

    testWidgets('survives a surface with no size yet', (tester) async {
      tester.view.physicalSize = Size.zero;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(build, descriptor: 'Profesionales'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('is read out, and gives the status bar back', (tester) async {
      useScreen(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(build, ready: false, descriptor: 'Profesionales'),
      );
      expect(find.bySemanticsLabel('Mano Profesionales'), findsOneWidget);
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.light,
      );

      await tester.pumpWidget(host(build, descriptor: 'Profesionales'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Mano Profesionales'), findsNothing);
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.dark,
      );
      semantics.dispose();
    });
  });
}

/// An app that counts how often it was mounted and touched.
class _App {
  int inits = 0;
  int taps = 0;

  late final Widget widget = _CountsInits(
    onInit: () => inits++,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => taps++,
    ),
  );
}

class _CountsInits extends StatefulWidget {
  const _CountsInits({required this.onInit, required this.child});

  final VoidCallback onInit;
  final Widget child;

  @override
  State<_CountsInits> createState() => _CountsInitsState();
}

class _CountsInitsState extends State<_CountsInits> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
