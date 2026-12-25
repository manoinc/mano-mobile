import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 560);

/// The middle of the door, before and after the camera leans in.
const Offset _nut = Offset(200, 439);

void main() {
  openingContract(
    ManoOpeningLlaveInglesa.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 700),
  );

  testWidgets('the door becomes a nut in the jaws of a wrench', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningLlaveInglesa.new, ready: false));
    await tester.pumpAndSettle();
    expect(
      await pixels(tester, [
        _nut,
        _nut.translate(16, 0),
        _nut.translate(90, 0),
      ]),
      [ManoColors.flame, Colors.white, ManoColors.ink],
      reason: 'its hole, its body, the handle',
    );
  });

  testWidgets('each turn shrinks the flame', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningLlaveInglesa.new));
    // A corner inside the approaching app, and the ground just under the nut.
    final points = [const Offset(30, 60), const Offset(200, 560)];
    await playOpen(tester, _arrive, const Duration(milliseconds: 335));
    expect(await pixels(tester, points), [kApp, ManoColors.flame]);
    await tester.pump(const Duration(milliseconds: 250));
    expect(await pixels(tester, points), [kApp, kApp]);
    await tester.pumpAndSettle();
  });
}
