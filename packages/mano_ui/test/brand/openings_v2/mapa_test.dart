import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 900);

/// In the pin's head, above the `m` it carries.
const Offset _head = Offset(200, 362);

void main() {
  openingContract(
    ManoOpeningMapa.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 500),
  );

  testWidgets('draws the streets, then drops the pin on the m', (tester) async {
    useScreen(tester);
    final edge = [for (var y = 0; y < 800; y++) Offset(30, y + .5)];
    await tester.pumpWidget(host(ManoOpeningMapa.new, ready: false));
    expect((await pixels(tester, edge)).toSet(), {ManoColors.flame});

    await playTo(tester, const Duration(milliseconds: 440));
    expect((await pixels(tester, edge)).toSet().length, greaterThan(1));
    expect(await pixel(tester, _head), isNot(Colors.white));

    await tester.pumpAndSettle();
    expect(await pixel(tester, _head), Colors.white);
    // The m rides in the pin, cut out in flame.
    final row = await pixels(tester, [
      for (var x = 160; x < 240; x++) Offset(x + .5, 405),
    ]);
    expect(row, contains(ManoColors.flame));
    expect(row, contains(Colors.white));
  });

  testWidgets('the ripple opens the app from the corner', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningMapa.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 250));
    final [corner, far] = await pixels(tester, [
      const Offset(200, 500),
      const Offset(4, 4),
    ]);
    expect(corner, kApp);
    expect(far, isNot(kApp));
    await tester.pumpAndSettle();
  });
}
