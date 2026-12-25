import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 860);

void main() {
  openingContract(
    ManoOpeningPuntoM.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 500),
  );

  testWidgets('one dot, then two, then the m', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuntoM.new, ready: false));
    const middle = Offset(200, 400);
    const sides = [Offset(171, 400), Offset(229, 400)];

    await playTo(tester, const Duration(milliseconds: 290));
    expect(await pixels(tester, [middle, ...sides]), [
      Colors.white,
      ManoColors.flame,
      ManoColors.flame,
    ]);

    await tester.pump(const Duration(milliseconds: 260));
    expect(await pixels(tester, [middle, ...sides]), [
      ManoColors.flame,
      Colors.white,
      Colors.white,
    ]);

    await tester.pumpAndSettle();
    expect(await pixel(tester, kLeg), Colors.white);
  });

  testWidgets('the app comes through the door', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuntoM.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 300));
    final [middle, corner] = await pixels(tester, [
      const Offset(200, 420),
      const Offset(4, 4),
    ]);
    expect(middle.g, greaterThan(middle.r), reason: 'the app, not the door');
    expect(corner, isNot(kApp), reason: 'not through it yet');
  });
}
