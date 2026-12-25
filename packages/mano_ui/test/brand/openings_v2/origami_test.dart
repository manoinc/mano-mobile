import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 960);

void main() {
  openingContract(
    ManoOpeningOrigami.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 480),
  );

  testWidgets('folds its corners in, then opens out into the m', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningOrigami.new, ready: false));
    const corner = Offset(160, 360);
    const middle = Offset(196, 390);

    await playTo(tester, const Duration(milliseconds: 180));
    expect(await pixels(tester, [corner, middle]), [
      Colors.white,
      Colors.white,
    ]);

    await tester.pump(const Duration(milliseconds: 240));
    final [folded, back] = await pixels(tester, [corner, middle]);
    expect(folded, ManoColors.flame);
    expect(back, isNot(Colors.white), reason: 'the back of the paper');
    expect(back, isNot(ManoColors.flame));

    await tester.pumpAndSettle();
    expect(await pixels(tester, [kLeg, const Offset(176, 420)]), [
      Colors.white,
      ManoColors.flame,
    ], reason: 'flat again, with the spare paper gone');
  });

  testWidgets('the splash opens like an envelope', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningOrigami.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 280));
    final [middle, edge] = await pixels(tester, [
      const Offset(200, 400),
      const Offset(200, 6),
    ]);
    expect(middle, kApp);
    expect(edge, isNot(kApp), reason: 'the top flap is still folding back');
  });
}
