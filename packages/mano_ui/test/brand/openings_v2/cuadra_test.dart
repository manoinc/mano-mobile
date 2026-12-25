import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 900);
const Duration _open = Duration(milliseconds: 500);

/// The middle of our door once the street has settled, and the pavement.
const Offset _door = Offset(200, 492);
const Offset _pavement = Offset(200, 790);

void main() {
  openingContract(ManoOpeningCuadra.new, arrive: _arrive, open: _open);

  testWidgets('the street slides in, then one door lights up', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningCuadra.new, ready: false));
    expect(await pixel(tester, _pavement), ManoColors.flame);

    await playTo(tester, const Duration(milliseconds: 660));
    expect(await pixels(tester, [_pavement, _door]), [
      ManoColors.ink,
      ManoColors.ink,
    ]);

    await tester.pumpAndSettle();
    expect(await pixel(tester, _door), Colors.white);
  });

  testWidgets('the camera goes in through that door', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningCuadra.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 340));

    final [middle, corner] = await pixels(tester, [
      kScreen.center(Offset.zero),
      const Offset(4, 4),
    ]);
    expect(middle, kApp);
    expect(corner, isNot(kApp), reason: 'not through it yet');
  });
}
