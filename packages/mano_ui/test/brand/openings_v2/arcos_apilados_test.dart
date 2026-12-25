import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 900);

/// Low on the screen: in the outer, middle and inner arch.
const List<Offset> _bands = [
  Offset(30, 780),
  Offset(100, 780),
  Offset(200, 780),
];

void main() {
  openingContract(
    ManoOpeningArcosApilados.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 500),
  );

  testWidgets('three arches climb one after another', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArcosApilados.new));
    const palette = ManoPalette.light;

    await playTo(tester, const Duration(milliseconds: 90));
    expect(await pixels(tester, _bands), List.filled(3, palette.clay));

    await tester.pump(const Duration(milliseconds: 460));
    expect(await pixels(tester, _bands), [
      palette.clay,
      palette.flame,
      palette.sand,
    ]);
  });

  testWidgets('and close into the m, the innermost as its door', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningArcosApilados.new, ready: false));
    await tester.pumpAndSettle();

    const door = Offset(200, 420);
    const besideDoor = Offset(180, 420);
    expect(await pixels(tester, [..._bands, kLeg, besideDoor, door]), [
      ...List.filled(3, ManoColors.flame),
      Colors.white,
      ManoColors.flame,
      Colors.white,
    ]);
  });
}
