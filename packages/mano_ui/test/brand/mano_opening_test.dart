import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/mano_doorway.dart';

const Key _app = Key('app');

Widget _host({
  bool animate = true,
  bool ready = true,
  bool disableAnimations = false,
  bool dark = false,
  String? descriptor,
  VoidCallback? onFirstFrame,
  Widget child = const ColoredBox(key: _app, color: ManoColors.flame),
}) => MaterialApp(
  theme: dark ? ManoTheme.dark() : ManoTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: ManoOpening(
      animate: animate,
      ready: ready,
      descriptor: descriptor,
      onFirstFrame: onFirstFrame,
      child: child,
    ),
  ),
);

/// The doorway leaves the tree when the app takes over.
bool _opening(WidgetTester tester) => tester.any(find.byType(ManoDoorway));

ManoDoorway _doorway(WidgetTester tester) =>
    tester.widget<ManoDoorway>(find.byType(ManoDoorway));

Finder _descriptorOpacity() => find
    .ancestor(of: find.text('Profesionales'), matching: find.byType(Opacity))
    .first;

void main() {
  group('first frame', () {
    testWidgets('takes the native splash down once, after painting', (
      tester,
    ) async {
      var removed = 0;
      Size? painted;
      await tester.pumpWidget(
        _host(
          onFirstFrame: () {
            removed++;
            painted = tester.getSize(find.byType(ManoDoorway));
          },
        ),
      );

      expect(removed, 1);
      expect(painted, isNot(Size.zero));

      await tester.pumpAndSettle();
      expect(removed, 1);
    });

    for (final dark in [false, true]) {
      testWidgets('is the m alone, shut (dark: $dark)', (tester) async {
        await tester.pumpWidget(_host(dark: dark, descriptor: 'Profesionales'));

        expect(_doorway(tester).letters, 0);
        expect(_doorway(tester).open, 0);
        expect(tester.widget<Opacity>(_descriptorOpacity()).opacity, 0);
      });
    }

    testWidgets('survives a surface with no size yet', (tester) async {
      tester.view.physicalSize = Size.zero;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(descriptor: 'Profesionales'));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('hand-off', () {
    testWidgets('a ready app waits exactly one opening, no longer', (
      tester,
    ) async {
      await tester.pumpWidget(_host());
      await tester.pump();

      const frame = Duration(milliseconds: 16);
      var waited = Duration.zero;
      while (_opening(tester)) {
        await tester.pump(frame);
        waited += frame;
      }

      // Each half starts on a frame of its own, hence the slack.
      expect(waited, greaterThanOrEqualTo(ManoMotion.opening));
      expect(waited, lessThanOrEqualTo(ManoMotion.opening + frame * 3));
      expect(find.byKey(_app), findsOneWidget);
    });

    testWidgets('spells the word before the door opens', (tester) async {
      await tester.pumpWidget(_host());
      await tester.pump();

      await tester.pump(ManoMotion.opening * 0.3);
      expect(_doorway(tester).letters, inExclusiveRange(0, 1));
      expect(_doorway(tester).open, 0);

      await tester.pump(ManoMotion.opening * 0.35);
      await tester.pump(ManoMotion.opening * 0.15);
      expect(_doorway(tester).letters, 1);
      expect(_doorway(tester).open, inExclusiveRange(0, 1));
    });

    testWidgets('rests on the finished word until the session loads', (
      tester,
    ) async {
      await tester.pumpWidget(_host(ready: false));
      await tester.pumpAndSettle();

      expect(_doorway(tester).letters, 1);
      expect(_doorway(tester).open, 0);

      await tester.pumpWidget(_host());
      await tester.pumpAndSettle();
      expect(_opening(tester), isFalse);
    });

    testWidgets('keeps the app it was building underneath', (tester) async {
      var built = 0;
      final child = _CountsInits(onInit: () => built++);

      await tester.pumpWidget(_host(child: child));
      expect(built, 1, reason: 'the app builds behind the splash');

      await tester.pumpAndSettle();
      expect(built, 1, reason: 'and is not thrown away at the hand-off');
    });

    testWidgets('does not replay when told not to animate', (tester) async {
      await tester.pumpWidget(_host(animate: false));
      await tester.pump();

      expect(_opening(tester), isFalse);
    });
  });

  group('skipping', () {
    testWidgets('a tap opens the door at once when the app is ready', (
      tester,
    ) async {
      await tester.pumpWidget(_host());
      await tester.pump();
      await tester.pump(ManoMotion.opening * 0.15);

      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(_doorway(tester).open, greaterThan(0));
      expect(_doorway(tester).letters, lessThan(1), reason: 'no jump');
    });

    testWidgets('a tap cannot open onto nothing, but is remembered', (
      tester,
    ) async {
      await tester.pumpWidget(_host(ready: false));
      await tester.pump();
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_doorway(tester).open, 0);

      await tester.pumpWidget(_host());
      await tester.pump(const Duration(milliseconds: 100));
      expect(_doorway(tester).open, greaterThan(0));
    });

    testWidgets('the app underneath never gets the tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      );
      await tester.pump();
      await tester.tapAt(const Offset(20, 20));
      expect(taps, 0);

      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      expect(taps, 1);
    });
  });

  group('reduced motion', () {
    testWidgets('shows the finished word still, then fades', (tester) async {
      await tester.pumpWidget(_host(ready: false, disableAnimations: true));
      await tester.pump();
      expect(_doorway(tester).letters, 1);

      await tester.pumpWidget(_host(disableAnimations: true));
      await tester.pump();
      await tester.pump(ManoMotion.openingReplay ~/ 2);
      expect(_doorway(tester).open, 0, reason: 'the camera does not move');

      await tester.pump(ManoMotion.openingReplay);
      await tester.pump();
      expect(_opening(tester), isFalse);
    });

    testWidgets('honours the iOS Reduce Motion setting too', (tester) async {
      // iOS reports reduceMotion, which MediaQuery does not carry.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await tester.pumpWidget(_host(ready: false));
      await tester.pump();

      expect(_doorway(tester).letters, 1);
    });
  });

  group('descriptor', () {
    testWidgets('arrives after the word and leaves with the door', (
      tester,
    ) async {
      await tester.pumpWidget(_host(ready: false, descriptor: 'Profesionales'));
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(_descriptorOpacity()).opacity, 1);

      await tester.pumpWidget(_host(descriptor: 'Profesionales'));
      await tester.pumpAndSettle();
      expect(find.text('Profesionales'), findsNothing);
    });

    testWidgets('is read out with the name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(ready: false, descriptor: 'Profesionales'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Mano Profesionales'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('puts the status bar back for the app it opens', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.light,
      reason: 'white on flame',
    );

    await tester.pumpAndSettle();
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.dark,
      reason: 'dark on the light page',
    );
  });
}

class _CountsInits extends StatefulWidget {
  const _CountsInits({required this.onInit});

  final VoidCallback onInit;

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
  Widget build(BuildContext context) => const SizedBox.expand();
}
