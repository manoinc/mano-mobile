import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/openings/timbre/timbre_rings.dart';

const Key _app = Key('app');
const Duration _length = Duration(milliseconds: 1000);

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
    child: ManoOpeningTimbre(
      animate: animate,
      ready: ready,
      descriptor: descriptor,
      onFirstFrame: onFirstFrame,
      child: child,
    ),
  ),
);

bool _opening(WidgetTester tester) => tester.any(find.byType(TimbreRings));

TimbreRings _layer(WidgetTester tester) =>
    tester.widget<TimbreRings>(find.byType(TimbreRings));

void main() {
  testWidgets('starts on the native frame and drops the splash once', (
    tester,
  ) async {
    var removed = 0;
    await tester.pumpWidget(_host(onFirstFrame: () => removed++));
    expect(removed, 1);
    expect(_layer(tester).ring, 0);
    expect(_layer(tester).reveal, 0);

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
    expect(_layer(tester).ring, 1);
    expect(_layer(tester).reveal, 0);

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
    expect(_layer(tester).ring, 1);
    expect(_layer(tester).reveal, 0);

    await tester.pumpWidget(_host(still: true));
    await tester.pump();
    await tester.pump(ManoMotion.openingReplay ~/ 2);
    expect(_layer(tester).reveal, 0, reason: 'no ring opens');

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
    expect(_layer(tester).ring, 1);
    expect(_layer(tester).reveal, 0);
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

  testWidgets('the second ring starts before the first has died', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_layer(tester).ring, inExclusiveRange(0, 1));
    expect(_layer(tester).reveal, 0);

    await tester.pump(const Duration(milliseconds: 130));
    await tester.pump(const Duration(milliseconds: 50));
    expect(_layer(tester).ring, inExclusiveRange(0, 1));
    expect(_layer(tester).reveal, greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('taps the hand once per ring, never under reduced motion', (
    tester,
  ) async {
    var haptics = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();
    expect(haptics, 2);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_host(still: true));
    await tester.pumpAndSettle();
    expect(haptics, 2);
  });

  testWidgets('rings go out for Mano and come in for Profesionales', (
    tester,
  ) async {
    await tester.pumpWidget(_host(ready: false));
    expect(_layer(tester).inward, isFalse);
    await tester.pumpWidget(_host(ready: false, descriptor: 'Profesionales'));
    expect(_layer(tester).inward, isTrue);
    await tester.pumpAndSettle();
  });

  test('the reveal uncovers the whole screen in both directions', () {
    const door = Offset(180, 400);
    const screen = Size(360, 780);
    final corner = screen.bottomRight(Offset.zero) - const Offset(1, 1);

    for (final inward in [false, true]) {
      Path flame(double t) =>
          timbreFlame(screen: screen, door: door, reveal: t, inward: inward);
      expect(flame(0).contains(door), isTrue);
      expect(flame(0).contains(corner), isTrue);
      expect(flame(1).contains(corner), isFalse);
      expect(flame(1).contains(door + const Offset(1, 1)), isFalse);
      expect(flame(0.5).contains(door), inward);
    }
  });
}

double _leaving(WidgetTester tester) => _layer(tester).reveal;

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
