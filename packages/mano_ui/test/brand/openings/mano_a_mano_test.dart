import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/openings/mano_a_mano/mano_a_mano_meeting.dart';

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
    child: ManoOpeningManoAMano(
      animate: animate,
      ready: ready,
      descriptor: descriptor,
      onFirstFrame: onFirstFrame,
      child: child,
    ),
  ),
);

bool _opening(WidgetTester tester) => tester.any(find.byType(ManoAManoMeeting));

ManoAManoMeeting _layer(WidgetTester tester) =>
    tester.widget<ManoAManoMeeting>(find.byType(ManoAManoMeeting));

void main() {
  testWidgets('starts on the native frame and drops the splash once', (
    tester,
  ) async {
    var removed = 0;
    await tester.pumpWidget(_host(onFirstFrame: () => removed++));
    expect(removed, 1);
    expect(_layer(tester).approach, 0);
    expect(_layer(tester).letters, 0);
    expect(_leaving(tester), 0);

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
    expect(_layer(tester).join, 1);
    expect(_layer(tester).letters, 1);
    expect(_leaving(tester), 0);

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
    expect(_layer(tester).join, 1);
    expect(_layer(tester).letters, 1);
    expect(_leaving(tester), 0);

    await tester.pumpWidget(_host(still: true));
    await tester.pump();
    await tester.pump(ManoMotion.openingReplay ~/ 2);
    expect(_layer(tester).join, 1, reason: 'nothing slides');
    expect(_leaving(tester), inExclusiveRange(0, 1));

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
    expect(_layer(tester).join, 1);
    expect(_layer(tester).letters, 1);
    expect(_leaving(tester), 0);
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

  testWidgets('meets, then joins, then spells the word', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_layer(tester).approach, inExclusiveRange(0, 1));
    expect(_layer(tester).join, 0);

    await tester.pump(const Duration(milliseconds: 250));
    expect(_layer(tester).join, inExclusiveRange(0, 1));
    expect(_layer(tester).letters, 0);

    await tester.pump(const Duration(milliseconds: 250));
    expect(_layer(tester).join, 1);
    expect(_layer(tester).letters, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
  });

  testWidgets('white ends on top for Mano, clay for Profesionales', (
    tester,
  ) async {
    await tester.pumpWidget(_host(ready: false));
    expect(_layer(tester).clayOnTop, isFalse);
    await tester.pumpWidget(_host(ready: false, descriptor: 'Profesionales'));
    expect(_layer(tester).clayOnTop, isTrue);
    await tester.pumpAndSettle();
  });

  test('both marks start and finish on the same spot', () {
    ({double white, double clay}) at(double approach, double join) =>
        meetingOffsets(
          screenWidth: 360,
          markWidth: 105,
          approach: approach,
          join: join,
        );

    expect(at(0, 0).white, 0);
    expect(at(0, 0).clay, greaterThan(180 + 52), reason: 'off screen');
    expect(at(1, 0).white, closeTo(-at(1, 0).clay, 0.001));
    expect(at(1, 0).clay, greaterThan(52), reason: 'side by side');
    expect(at(1, 1).white, 0);
    expect(at(1, 1).clay, 0);
  });
}

/// How far the splash has faded.
double _leaving(WidgetTester tester) =>
    1 -
    tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byType(ManoAManoMeeting),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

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
