import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 760);

/// Where the pin's tip lands, and a point beside it that only an arch covers.
const Offset _tip = Offset(200, 460);
const Offset _besideTip = Offset(170, 440);

void main() {
  openingContract(
    ManoOpeningArcoPin.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 540),
  );

  testWidgets('the arch pinches into a pin and lands', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArcoPin.new, ready: false));

    Future<int> widthAbove(Offset tip) async {
      final row = [for (var x = 100; x < 300; x++) Offset(x + .5, tip.dy - 8)];
      final seen = await pixels(tester, row);
      return seen.where((c) => c == Colors.white).length;
    }

    // Mid-air the tip is up here; nothing is left where it will land.
    await playTo(tester, const Duration(milliseconds: 440));
    expect(await widthAbove(_tip), 0);

    await tester.pumpAndSettle();
    expect(await widthAbove(_tip), inInclusiveRange(1, 20));
    expect(await pixels(tester, [_besideTip, const Offset(168, 350)]), [
      ManoColors.flame,
      Colors.white,
    ]);
  });

  testWidgets('the ripple opens the app from where it landed', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArcoPin.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 220));

    expect(await pixels(tester, [_tip + const Offset(0, 12), Offset.zero]), [
      kApp,
      ManoColors.flame,
    ]);
  });
}
