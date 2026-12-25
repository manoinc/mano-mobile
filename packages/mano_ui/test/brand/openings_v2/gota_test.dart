import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 980);

void main() {
  openingContract(
    ManoOpeningGota.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 520),
  );

  testWidgets('the flame draws in to a blob, then settles into the m', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningGota.new, ready: false));
    const middle = Offset(200, 400);

    await playTo(tester, const Duration(milliseconds: 680));
    expect(await pixels(tester, [kGround, middle, const Offset(155, 428)]), [
      ManoColors.sand,
      ManoColors.flame,
      ManoColors.sand,
    ]);

    await tester.pumpAndSettle();
    expect(await pixels(tester, [kGround, kLeg]), [
      ManoColors.sand,
      ManoColors.flame,
    ]);
  });

  testWidgets('the m drains into its door', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningGota.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 200));
    expect(await pixels(tester, [kLeg, const Offset(200, 424)]), [
      ManoColors.sand,
      ManoColors.flame,
    ]);
  });

  testWidgets('reduced motion fades the native still', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(
      host(ManoOpeningGota.new, ready: false, disableAnimations: true),
    );
    await tester.pumpAndSettle();
    expect(await pixels(tester, [kGround, kLeg]), [
      ManoColors.flame,
      Colors.white,
    ]);
  });
}
