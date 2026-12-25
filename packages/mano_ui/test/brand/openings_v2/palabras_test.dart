import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1000);

void main() {
  openingContract(
    ManoOpeningPalabras.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 450),
  );

  testWidgets('flicks through the trades in order', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPalabras.new));
    await tester.pump();

    var last = 0;
    for (final (ms, trade) in [
      (190, 'plomero'),
      (320, 'electricista'),
      (450, 'pintora'),
      (580, 'cerrajero'),
      (710, 'aseo'),
    ]) {
      await tester.pump(Duration(milliseconds: ms - last));
      last = ms;
      expect(find.text(trade), findsOneWidget, reason: '$trade at $ms ms');
      final off = tester.getCenter(find.text(trade)).dy - kScreen.height / 2;
      expect(off.abs(), lessThan(4), reason: '$trade is centred');
    }
    await tester.pumpAndSettle();
  });

  testWidgets('lands on the wordmark, then the app is the next word', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPalabras.new, ready: false));
    await tester.pumpAndSettle();
    expect(
      await pixels(tester, [OpeningPoints.restingM, OpeningPoints.restingN]),
      [Colors.white, Colors.white],
    );

    await tester.pumpWidget(host(ManoOpeningPalabras.new));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 225));
    expect(await pixels(tester, [const Offset(30, 4), const Offset(30, 796)]), [
      ManoColors.flame,
      kApp,
    ]);
    await tester.pumpAndSettle();
  });
}
