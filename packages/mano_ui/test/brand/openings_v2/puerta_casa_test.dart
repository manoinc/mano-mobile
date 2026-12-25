import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 750);

void main() {
  openingContract(
    ManoOpeningPuertaCasa.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 650),
  );

  testWidgets('the legs fold up into a roof, and the house gets a door', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuertaCasa.new, ready: false));
    // Where the m's left leg stood once the house is full size, its roof's peak, and its wall.
    const points = [Offset(126, 480), Offset(200, 330), Offset(155, 470)];
    expect(await pixels(tester, points), everyElement(ManoColors.flame));

    await tester.pumpAndSettle();
    expect(await pixels(tester, points), [
      ManoColors.flame,
      Colors.white,
      Colors.white,
    ]);
    expect(await pixel(tester, const Offset(200, 470)), ManoColors.flame);
  });

  testWidgets('the app shows through the house before it fills the screen', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuertaCasa.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 300));

    final [doorway, corner] = await pixels(tester, [
      const Offset(205, 480),
      const Offset(4, 4),
    ]);
    expect(doorway.g, greaterThan(doorway.r), reason: 'the app');
    expect(corner, ManoColors.flame);
  });
}
