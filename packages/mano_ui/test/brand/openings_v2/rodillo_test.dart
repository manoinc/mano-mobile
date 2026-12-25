import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 420);
const Duration _open = Duration(milliseconds: 1130);

const Offset _left = Offset(20, 700);
const Offset _right = Offset(380, 100);

void main() {
  openingContract(ManoOpeningRodillo.new, arrive: _arrive, open: _open);

  testWidgets('paints nothing until the app is ready', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRodillo.new, ready: false));
    await tester.pumpAndSettle();
    final seen = await pixels(tester, [
      for (var y = 4.0; y < 800; y += 12) ...[Offset(4, y), Offset(396, y)],
    ]);
    expect(seen, isNot(contains(kApp)));
  });

  testWidgets('paints the app a side at a time and leaves the m for last', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRodillo.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 480));
    expect(await pixels(tester, [_left, _right, kLeg]), [
      kApp,
      ManoColors.flame,
      Colors.white,
    ]);

    await tester.pump(const Duration(milliseconds: 300));
    expect(await pixels(tester, [_left, _right, kLeg]), [
      kApp,
      kApp,
      Colors.white,
    ]);
    await tester.pumpAndSettle();
  });
}
