import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/openings/baldosas/baldosas_floor.dart';

const Key _app = Key('app');
const Duration _length = Duration(milliseconds: 1300);

Widget _host({
  bool animate = true,
  bool ready = true,
  bool still = false,
  String? descriptor,
  VoidCallback? onFirstFrame,
  Widget child = const SizedBox.expand(key: _app),
}) => MaterialApp(
  theme: ManoTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: ManoOpeningBaldosas(
      animate: animate,
      ready: ready,
      descriptor: descriptor,
      onFirstFrame: onFirstFrame,
      child: child,
    ),
  ),
);

bool _opening(WidgetTester tester) => tester.any(find.byType(BaldosasFloor));

BaldosasFloor _layer(WidgetTester tester) =>
    tester.widget<BaldosasFloor>(find.byType(BaldosasFloor));

void main() {
  testWidgets('starts on the native frame and drops the splash once', (
    tester,
  ) async {
    var removed = 0;
    await tester.pumpWidget(_host(onFirstFrame: () => removed++));
    expect(removed, 1);
    expect(_layer(tester).letters, 0);
    expect(_layer(tester).wave, 0);

    await tester.pumpAndSettle();
    expect(removed, 1);
  });

  testWidgets('survives a surface with no size yet', (tester) async {
    tester.view.physicalSize = Size.zero;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(descriptor: 'Profesionales'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('hands over to a ready app after exactly its own length', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.pump();

    const frame = Duration(milliseconds: 16);
    var waited = Duration.zero;
    while (_opening(tester) && waited < _length * 2) {
      await tester.pump(frame);
      waited += frame;
    }

    expect(waited, greaterThanOrEqualTo(_length));
    expect(waited, lessThanOrEqualTo(_length + frame * 3));
    expect(find.byKey(_app), findsOneWidget);
  });

  testWidgets('builds the app underneath once and never remounts it', (
    tester,
  ) async {
    var built = 0;
    final child = _CountsInits(onInit: () => built++);

    await tester.pumpWidget(_host(child: child));
    expect(built, 1);
    await tester.pumpAndSettle();
    expect(built, 1);
  });

  testWidgets('holds on the finished frame until the app is ready', (
    tester,
  ) async {
    await tester.pumpWidget(_host(ready: false));
    await tester.pumpAndSettle();
    expect(_layer(tester).letters, 1);
    expect(_layer(tester).wave, 0);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();
    expect(_opening(tester), isFalse);
  });

  testWidgets('a tap skips ahead, and the app never gets it', (tester) async {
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
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_leaving(tester), greaterThan(0));
    expect(taps, 0);
    await tester.pumpAndSettle();
  });

  testWidgets('a tap before the app is ready is remembered', (tester) async {
    await tester.pumpWidget(_host(ready: false));
    await tester.pump();
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 50));
    expect(_leaving(tester), 0);

    await tester.pumpWidget(_host());
    await tester.pump(const Duration(milliseconds: 100));
    expect(_leaving(tester), greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('goes straight to the app when told not to animate', (
    tester,
  ) async {
    await tester.pumpWidget(_host(animate: false));
    await tester.pump();
    expect(_opening(tester), isFalse);
  });

  testWidgets('reduced motion holds a still mark, then only fades', (
    tester,
  ) async {
    await tester.pumpWidget(_host(ready: false, still: true));
    await tester.pump();
    expect(_layer(tester).letters, 1);
    expect(_layer(tester).wave, 0);

    await tester.pumpWidget(_host(still: true));
    await tester.pump();
    await tester.pump(ManoMotion.openingReplay ~/ 2);
    expect(_layer(tester).wave, 0, reason: 'no tile turns');

    await tester.pump(ManoMotion.openingReplay);
    await tester.pump();
    expect(_opening(tester), isFalse);
  });

  testWidgets('honours the iOS Reduce Motion setting too', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(_host(ready: false));
    await tester.pump();
    expect(_layer(tester).letters, 1);
    expect(_layer(tester).wave, 0);
  });

  testWidgets('reads the descriptor out with the name', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(ready: false, descriptor: 'Profesionales'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Mano Profesionales'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('puts the status bar back for the app', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('spells the word before the wave', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(_layer(tester).letters, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 230));
    expect(_layer(tester).letters, 1);
    expect(_layer(tester).wave, 0);
    await tester.pumpAndSettle();
  });

  group('the wave', () {
    const screen = Size(360, 780);

    test('covers the screen with a phone-sized number of tiles', () {
      final tiles = baldosasTiles(screen);
      expect(tiles.length, lessThan(80));
      expect(
        tiles
            .reduce((a, b) => a.expandToInclude(b))
            .contains(screen.bottomRight(Offset.zero) - const Offset(1, 1)),
        isTrue,
      );
    });

    test('leaves from the m, or from the bottom edge', () {
      const m = Offset(80, 390);
      double turn(Offset tile, {required bool fromBottom}) => baldosaTurn(
        tile: tile,
        screen: screen,
        origin: m,
        fromBottom: fromBottom,
        wave: 0.5,
      );
      const near = Offset(90, 390);
      const top = Offset(90, 20);
      const bottom = Offset(90, 760);

      expect(
        turn(near, fromBottom: false),
        greaterThan(turn(top, fromBottom: false)),
      );
      expect(
        turn(bottom, fromBottom: true),
        greaterThan(turn(near, fromBottom: true)),
      );
    });

    test('has every tile flat at the start and over at the end', () {
      for (final fromBottom in [false, true]) {
        for (final tile in baldosasTiles(screen)) {
          double turn(double wave) => baldosaTurn(
            tile: tile.center,
            screen: screen,
            origin: const Offset(80, 390),
            fromBottom: fromBottom,
            wave: wave,
          );
          expect(turn(0), 0);
          expect(turn(1), 1);
        }
      }
    });
  });
}

double _leaving(WidgetTester tester) => _layer(tester).wave;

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
