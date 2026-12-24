import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'stage_contract.dart';

Widget _trazo({
  required Widget child,
  required bool animate,
  required bool ready,
  String? descriptor,
  VoidCallback? onFirstFrame,
}) => ManoOpeningTrazo(
  animate: animate,
  ready: ready,
  descriptor: descriptor,
  onFirstFrame: onFirstFrame,
  child: child,
);

void main() {
  openingContract(_trazo, total: const Duration(milliseconds: 1350));

  final centre = phone.center(Offset.zero);

  // The m is 64 high and centred while it is drawn.
  final m = Rect.fromCenter(center: centre, width: 105, height: 64);
  final insideLeg = Offset(m.left + 12, centre.dy + 10);
  final insideDoor = Offset(centre.dx, centre.dy + 21);

  Future<Frame> after(WidgetTester tester, int ms, {String? line}) async {
    usePhone(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(_trazo, descriptor: line));
    await tester.pump();
    await play(tester, ms);
    return frame(tester);
  }

  /// How much of [area] has something drawn on it.
  int drawn(Frame frame, Rect area) {
    var count = 0;
    for (var y = area.top; y < area.bottom; y++) {
      for (var x = area.left; x < area.right; x++) {
        if (frame.at(x, y) != ManoColors.flame) count++;
      }
    }
    return count;
  }

  testWidgets('empties the m to an outline, then fills it in', (tester) async {
    for (final (ms, filled) in [(0, true), (650, false), (900, true)]) {
      final now = await after(tester, ms);
      for (final spot in [insideLeg, insideDoor]) {
        expect(
          now.at(spot.dx, spot.dy) == Colors.white,
          filled,
          reason: '$spot at $ms ms',
        );
      }
    }
  });

  testWidgets('draws the arch before the door', (tester) async {
    final foot = Rect.fromLTRB(
      centre.dx - 13,
      m.bottom - 3,
      centre.dx + 13,
      m.bottom + 1,
    );

    expect((await after(tester, 380)).has(Colors.white, foot), isFalse);
    expect((await after(tester, 690)).has(Colors.white, foot), isTrue);
  });

  testWidgets('measures the m for the provider, and tidies up after', (
    tester,
  ) async {
    final beside = Rect.fromLTRB(0, m.top - 20, m.left - 4, m.bottom + 20);
    const line = 'Profesionales';

    expect(drawn(await after(tester, 690), beside), 0);
    expect(drawn(await after(tester, 690, line: line), beside), greaterThan(0));
    expect(drawn(await after(tester, 900, line: line), beside), 0);
  });

  testWidgets('spells the word before it fades', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_trazo, ready: false));
    await tester.pumpAndSettle();
    final held = await frame(tester);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      host(
        ({
          required child,
          required animate,
          required ready,
          descriptor,
          onFirstFrame,
        }) => ManoOpening(ready: ready, child: child),
        ready: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(held.raw, (await frame(tester)).raw);
  });
}
