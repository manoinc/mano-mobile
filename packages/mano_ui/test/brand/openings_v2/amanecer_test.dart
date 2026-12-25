import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 800);

void main() {
  openingContract(
    ManoOpeningAmanecer.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 480),
  );

  testWidgets('a flame sun carries the m up over the rooftops', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningAmanecer.new, ready: false));
    await playTo(tester, const Duration(milliseconds: 300));
    expect(await pixel(tester, kLeg), isNot(Colors.white), reason: 'set');

    await tester.pumpAndSettle();
    expect(
      await pixels(tester, [
        kLeg,
        const Offset(200, 330),
        const Offset(4, 796),
      ]),
      [Colors.white, ManoColors.flame, ManoPalette.light.ink],
    );
  });

  testWidgets('the sky is light before the sun is up', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningAmanecer.new));
    await playTo(tester, const Duration(milliseconds: 400));

    expect(
      await pixels(tester, [const Offset(20, 620), const Offset(200, 600)]),
      [ManoPalette.light.sand, ManoColors.flame],
    );
  });

  testWidgets('day breaks from the horizon up', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningAmanecer.new, ready: false));
    await tester.pumpAndSettle();

    final [low, high] = await pixels(tester, [
      const Offset(20, 560),
      const Offset(20, 4),
    ]);
    expect(high, ManoColors.flame, reason: 'white status bar icons still read');
    expect(low, ManoPalette.light.sand);
  });
}
