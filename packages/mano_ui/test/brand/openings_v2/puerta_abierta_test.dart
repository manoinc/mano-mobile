import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 550);

void main() {
  openingContract(
    ManoOpeningPuertaAbierta.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 750),
  );

  testWidgets('the door swings on its left edge, over a shadow', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningPuertaAbierta.new));
    // Inside the doorway, by its hinge and by its free edge.
    const points = [Offset(165, 470), Offset(234, 470)];

    await playOpen(tester, _arrive, const Duration(milliseconds: 0));
    expect(await pixels(tester, points), everyElement(Colors.white));

    await tester.pump(const Duration(milliseconds: 250));
    final [hinge, free] = await pixels(tester, points);
    expect(hinge.g, closeTo(hinge.r, 0.02), reason: 'still the white leaf');
    expect(free.g, greaterThan(free.r), reason: 'the app');
    expect(free.g, lessThan(kApp.g), reason: 'in the shadow');
  });
}
