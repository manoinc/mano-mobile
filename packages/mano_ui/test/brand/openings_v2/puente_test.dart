import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 840);

/// In the crown where the halves meet, and in the left half's leg.
const Offset _keystone = Offset(200, 250);
const Offset _leg = Offset(40, 700);

void main() {
  openingContract(
    ManoOpeningPuente.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 500),
  );

  testWidgets('nothing but the m is on the first frame', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuente.new));

    final edges = [
      for (var y = 0; y < 800; y += 4) ...[
        Offset(2, y + .5),
        Offset(397, y + .5),
      ],
    ];
    expect(await pixels(tester, edges), everyElement(ManoColors.flame));
  });

  testWidgets('two halves swing up and meet in the middle', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuente.new));

    await playTo(tester, const Duration(milliseconds: 150));
    expect(await pixel(tester, _keystone), ManoColors.flame);

    await tester.pump(const Duration(milliseconds: 330));
    expect(await pixels(tester, [_keystone, _leg]), [
      Colors.white,
      Colors.white,
    ]);
  });

  testWidgets('the bridge closes into the m', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuente.new, ready: false));
    await tester.pumpAndSettle();

    const door = Offset(200, 420);
    expect(await pixels(tester, [_keystone, _leg, kLeg, door]), [
      ManoColors.flame,
      ManoColors.flame,
      Colors.white,
      Colors.white,
    ]);
  });
}
