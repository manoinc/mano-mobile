import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1000);

void main() {
  openingContract(
    ManoOpeningBurbujas.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 460),
  );

  /// How many of a grid of points are bare flame.
  Future<double> flame(WidgetTester tester) async {
    final seen = await pixels(tester, [
      for (var x = 10.0; x < 400; x += 20)
        for (var y = 10.0; y < 800; y += 20) Offset(x, y),
    ]);
    return seen.where((colour) => colour == ManoColors.flame).length /
        seen.length;
  }

  testWidgets('the field fills the screen, then falls and leaves the m', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningBurbujas.new, ready: false));
    expect(await flame(tester), greaterThan(.95));

    await playTo(tester, const Duration(milliseconds: 470));
    expect(await flame(tester), lessThan(.6));
    expect(
      await pixel(tester, const Offset(200, 412)),
      Colors.white,
      reason: 'the middle one covers the gap over the door',
    );

    await tester.pumpAndSettle();
    expect(await flame(tester), greaterThan(.95));
    expect(await pixel(tester, kLeg), Colors.white);
  });

  testWidgets('the last bubble is the app', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningBurbujas.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 180));
    expect(await pixels(tester, [const Offset(200, 420), kGround]), [
      kApp,
      ManoColors.flame,
    ]);
  });
}
