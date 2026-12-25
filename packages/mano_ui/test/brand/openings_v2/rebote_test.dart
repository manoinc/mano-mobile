import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 840);

/// The foot of the door, which stays in the middle however flat the `m` is.
const Offset _foot = Offset(200, 429.5);

void main() {
  openingContract(
    ManoOpeningRebote.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 680),
  );

  testWidgets('it leaves, drops in and lands three times', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRebote.new));
    await tester.pump();

    final landed = <bool>[];
    var now = 0;
    for (final time in [300, 480, 625, 740]) {
      await tester.pump(Duration(milliseconds: time - now));
      now = time;
      landed.add(await pixel(tester, _foot) == Colors.white);
    }
    await tester.pump(const Duration(milliseconds: 116));
    await tester.pump();
    for (final step in [70, 80]) {
      await tester.pump(Duration(milliseconds: step));
      landed.add(await pixel(tester, _foot) == Colors.white);
    }
    expect(landed, [false, true, false, true, false, true]);
    await tester.pumpAndSettle();
  });

  testWidgets('the floor gives way first, then the wall', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRebote.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 440));
    expect(
      await pixels(tester, [const Offset(200, 780), const Offset(200, 20)]),
      [kApp, ManoColors.flame],
    );
  });
}
