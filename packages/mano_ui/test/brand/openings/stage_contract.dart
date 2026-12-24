import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

/// Builds one splash direction with the contract they all share.
typedef BuildOpening = Widget Function({
  required Widget child,
  required bool animate,
  required bool ready,
  String? descriptor,
  VoidCallback? onFirstFrame,
});

/// The app's page in these tests; no opening paints this colour.
const Color appColor = Color(0xFF00FF00);

const Size phone = Size(384, 832);
const Key _shot = Key('shot');

Widget host(
  BuildOpening build, {
  bool animate = true,
  bool ready = true,
  bool still = false,
  bool dark = false,
  String? descriptor,
  VoidCallback? onFirstFrame,
  Widget child = const ColoredBox(color: appColor, child: SizedBox.expand()),
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: dark ? ManoTheme.dark() : ManoTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(size: phone, disableAnimations: still),
    child: RepaintBoundary(
      key: _shot,
      child: build(
        child: child,
        animate: animate,
        ready: ready,
        descriptor: descriptor,
        onFirstFrame: onFirstFrame,
      ),
    ),
  ),
);

void usePhone(WidgetTester tester) {
  tester.view.physicalSize = phone;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Runs the clock in phone-sized frames, as the two halves chain frame to frame.
Future<void> play(WidgetTester tester, int milliseconds) async {
  for (var spent = 0; spent < milliseconds; spent += 10) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

/// What is on screen, readable pixel by pixel.
class Frame {
  Frame(this.bytes, this.width);

  final ByteData bytes;
  final int width;

  Color at(double x, double y) {
    final i = (y.floor() * width + x.floor()) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  /// Whether any pixel of [area] is [color].
  bool has(Color color, Rect area) {
    for (var y = area.top; y < area.bottom; y++) {
      for (var x = area.left; x < area.right; x++) {
        if (at(x, y) == color) return true;
      }
    }
    return false;
  }

  Uint8List get raw => bytes.buffer.asUint8List();
}

Future<Frame> frame(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return Frame(bytes!, phone.width.toInt());
  }))!;
}

final Finder _mark = find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      (widget.properties.label?.startsWith('Mano') ?? false),
);

bool isOpening(WidgetTester tester) => tester.any(_mark);

/// Everything a direction owes the apps, whatever it looks like.
void openingContract(BuildOpening build, {required Duration total}) {
  const step = Duration(milliseconds: 10);

  for (final dark in [false, true]) {
    testWidgets('starts on the frame the phone drew (dark: $dark)', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(
        host(build, dark: dark, descriptor: 'Profesionales'),
      );
      final first = await frame(tester);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        host(
          ({
            required child,
            required animate,
            required ready,
            descriptor,
            onFirstFrame,
          }) => ManoOpening(child: child),
          dark: dark,
        ),
      );
      final native = await frame(tester);

      expect(first.raw, native.raw);
    });
  }

  testWidgets('reports its first frame once, after painting it', (
    tester,
  ) async {
    var reported = 0;
    await tester.pumpWidget(host(build, onFirstFrame: () => reported++));
    expect(reported, 1);

    await tester.pumpAndSettle();
    expect(reported, 1);
  });

  testWidgets('hands a ready app over on time', (tester) async {
    await tester.pumpWidget(host(build));
    await tester.pump();

    var waited = Duration.zero;
    while (isOpening(tester)) {
      await tester.pump(step);
      waited += step;
    }

    expect(waited, greaterThanOrEqualTo(total));
    expect(waited, lessThanOrEqualTo(total + step * 3));
  });

  testWidgets('builds the app once, underneath', (tester) async {
    var built = 0;
    final child = _CountsInits(onInit: () => built++);

    await tester.pumpWidget(host(build, child: child));
    expect(built, 1);

    await tester.pumpAndSettle();
    expect(built, 1);
    expect(tester.getRect(find.byWidget(child)).topLeft, Offset.zero);
  });

  testWidgets('holds still until the app is ready', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(build, ready: false));
    await tester.pumpAndSettle();
    final held = await frame(tester);

    await tester.pump(const Duration(seconds: 3));
    expect((await frame(tester)).raw, held.raw);
    expect(held.has(appColor, Offset.zero & phone), isFalse);

    await tester.pumpWidget(host(build));
    await tester.pumpAndSettle();
    expect(isOpening(tester), isFalse);
  });

  testWidgets('goes straight to the app when told not to animate', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(host(build, animate: false));

    expect(isOpening(tester), isFalse);
    expect((await frame(tester)).at(5, 5), appColor);
  });

  testWidgets('reduced motion shows the finished still, then fades', (
    tester,
  ) async {
    usePhone(tester);
    const line = 'Profesionales';
    await tester.pumpWidget(host(build, ready: false, descriptor: line));
    await tester.pumpAndSettle();
    final finished = await frame(tester);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      host(build, ready: false, still: true, descriptor: line),
    );
    await tester.pump();
    expect((await frame(tester)).raw, finished.raw);

    await tester.pumpWidget(host(build, still: true, descriptor: line));
    await play(tester, ManoMotion.openingReplay.inMilliseconds ~/ 2);
    final fading = await frame(tester);
    for (final corner in [const Offset(2, 2), const Offset(380, 828)]) {
      final color = fading.at(corner.dx, corner.dy);
      expect(color, isNot(appColor), reason: 'nothing slides away');
      expect(color, isNot(finished.at(corner.dx, corner.dy)));
    }

    await play(tester, ManoMotion.openingReplay.inMilliseconds);
    expect(isOpening(tester), isFalse);
  });

  testWidgets('a tap skips the rest, once there is an app to show', (
    tester,
  ) async {
    await tester.pumpWidget(host(build, ready: false));
    await tester.pump();
    await play(tester, 50);
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(total * 2);
    expect(isOpening(tester), isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(build));
    await tester.pump();
    await play(tester, 50);
    await tester.tapAt(const Offset(20, 20));
    await play(tester, total.inMilliseconds - 150);
    expect(isOpening(tester), isFalse);
  });

  testWidgets('keeps taps from the app until it is over', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        build,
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

  testWidgets('survives a surface with no size yet', (tester) async {
    tester.view.physicalSize = Size.zero;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host(build, descriptor: 'Profesionales'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('is read out by name, once', (tester) async {
    await tester.pumpWidget(
      host(build, ready: false, descriptor: 'Profesionales'),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Mano Profesionales'), findsOneWidget);
    expect(find.bySemanticsLabel('Profesionales'), findsNothing);
  });

  testWidgets('puts the status bar back for the app', (tester) async {
    await tester.pumpWidget(host(build));
    await tester.pump();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);

    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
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
