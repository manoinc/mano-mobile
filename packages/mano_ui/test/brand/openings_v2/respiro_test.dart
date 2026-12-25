import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1050);

void main() {
  openingContract(
    ManoOpeningRespiro.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 450),
  );

  /// How far above the centre anything is drawn, down the middle strip.
  Future<double> reach(WidgetTester tester) async {
    final points = [
      for (var y = 200; y < 400; y++)
        for (var x = 170; x < 230; x += 2) Offset(x + .5, y + .5),
    ];
    final seen = await pixels(tester, points);
    for (final (i, colour) in seen.indexed) {
      if (colour != ManoColors.flame) return 400 - points[i].dy;
    }
    return 0;
  }

  testWidgets('breathes in once, then out into the m', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRespiro.new, ready: false));
    final small = await reach(tester);

    await playTo(tester, const Duration(milliseconds: 600));
    expect(await reach(tester), greaterThan(small * 2.5));

    await tester.pumpAndSettle();
    expect(await reach(tester), small);
    expect(await pixel(tester, kLeg), Colors.white);
  });

  testWidgets('the next breath has the app inside it', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRespiro.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 260));
    final middle = await pixels(tester, [
      for (var x = 180; x < 220; x++) Offset(x + .5, 400),
    ]);
    expect(middle, contains(kApp));
    expect(await pixel(tester, const Offset(4, 4)), ManoColors.flame);
    await tester.pumpAndSettle();
  });
}
