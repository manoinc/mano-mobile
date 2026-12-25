import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 840);

void main() {
  openingContract(
    ManoOpeningArcoElastico.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 600),
  );

  /// How far up the screen the shape reaches, down its middle.
  Future<double> crown(WidgetTester tester) async {
    final column = [for (var y = 0; y < 800; y++) Offset(200, y + .5)];
    final seen = await pixels(tester, column);
    return column[seen.indexOf(Colors.white)].dy;
  }

  testWidgets('springs up past its height, then lands as the m', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArcoElastico.new, ready: false));
    final rest = await crown(tester);

    await tester.pump();
    final seen = <double>[];
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      seen.add(await crown(tester));
    }
    final peak = seen.reduce((a, b) => a < b ? a : b);
    expect(peak, lessThan(rest - 150), reason: 'a tall arch');
    expect(
      seen.skip(seen.indexOf(peak)).any((y) => y > peak + 8),
      isTrue,
      reason: 'overshoots, then falls back',
    );

    await tester.pumpAndSettle();
    expect(await crown(tester), closeTo(rest, 1));
  });

  testWidgets('a bar pulls the app up behind it', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArcoElastico.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 420));

    expect(await pixels(tester, [const Offset(200, 796), Offset.zero]), [
      kApp,
      ManoColors.flame,
    ]);
  });
}
