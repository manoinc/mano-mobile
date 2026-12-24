import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'arco/opening_contract.dart';

const Offset _corner = Offset(4, 4);

void main() {
  openingContract(
    ManoOpeningLuz.new,
    arrive: const Duration(milliseconds: 950),
    open: const Duration(milliseconds: 200),
  );

  testWidgets('the lights go out on a dim mark', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningLuz.new));
    await playTo(tester, const Duration(milliseconds: 210));

    final [ground, mark] = await pixels(tester, [kGround, kLeg]);
    expect(ground, ManoColors.ink);
    expect(mark, isNot(ManoColors.ink));
    expect(mark.computeLuminance(), lessThan(0.3));
  });

  testWidgets('the light spreads from the door to the corners', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningLuz.new));
    await playTo(tester, const Duration(milliseconds: 300));

    final [door, corner] = await pixels(tester, [
      const Offset(200, 375),
      _corner,
    ]);
    expect(door.r, greaterThan(corner.r));
  });

  testWidgets('the requester ends on flame, whatever the theme', (
    tester,
  ) async {
    useScreen(tester);
    for (final dark in [false, true]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        host(ManoOpeningLuz.new, ready: false, dark: dark),
      );
      await tester.pumpAndSettle();
      expect(await pixels(tester, [kGround, _corner]), [
        ManoColors.flame,
        ManoColors.flame,
      ]);
    }
  });

  testWidgets('the provider keeps ink and lights only the mark', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(
      host(ManoOpeningLuz.new, ready: false, descriptor: 'Profesionales'),
    );
    await tester.pumpAndSettle();

    final m = OpeningPoints.restingM;
    expect(await pixels(tester, [kGround, m]), [ManoColors.ink, Colors.white]);
  });
}
