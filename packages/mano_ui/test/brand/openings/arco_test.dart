import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'arco/opening_contract.dart';

/// Low on the screen, and the top corner the arch reaches last.
const Offset _foot = Offset(200, 780);
const Offset _corner = Offset(396, 4);

const Duration _arrive = Duration(milliseconds: 550);

void main() {
  openingContract(
    ManoOpeningArco.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 700),
  );

  testWidgets('waits on white letters over flame', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArco.new, ready: false));
    await tester.pumpAndSettle();

    final n = _letterN;
    expect(await pixels(tester, [_foot, n]), [ManoColors.flame, Colors.white]);
  });

  testWidgets('the arch climbs from the bottom, carrying the app', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArco.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 275));

    expect(await pixels(tester, [_foot, _corner]), [kApp, ManoColors.flame]);
  });

  testWidgets('the word turns flame where the arch has passed', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArco.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 545));

    expect(await pixel(tester, _letterN), ManoColors.flame);
    expect(await pixel(tester, _corner), isNot(ManoColors.flame));
  });

  testWidgets('the provider sends a second arch ahead', (tester) async {
    Future<int> flameLeft(String? descriptor) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        host(ManoOpeningArco.new, descriptor: descriptor),
      );
      await playOpen(tester, _arrive, const Duration(milliseconds: 250));
      final column = [for (var y = 0; y < 800; y += 4) Offset(20, y + 0.0)];
      final seen = await pixels(tester, column);
      return seen.where((c) => c == ManoColors.flame).length;
    }

    useScreen(tester);
    expect(await flameLeft('Profesionales'), lessThan(await flameLeft(null)));
  });
}

/// The left stem of the resting word's `n`.
Offset get _letterN {
  final scale =
      ManoLockup.openingHeightFor(kScreen.width) / kManoWordmarkSize.height;
  return kScreen.center(Offset.zero) +
      Offset(850 - kManoWordmarkSize.width / 2, 60) * scale;
}
