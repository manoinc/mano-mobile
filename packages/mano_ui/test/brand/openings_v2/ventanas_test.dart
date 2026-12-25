import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1000);
const Duration _open = Duration(milliseconds: 500);

/// Just inside the corner of each window, clear of its glyph.
final List<Offset> _windows = [
  for (var row = 0; row < 3; row++)
    for (var column = 0; column < 3; column++)
      Offset(200 - 94 + column * 68 + 5, 368 - 24 - 188 + row * 68 + 26),
];

void main() {
  openingContract(ManoOpeningVentanas.new, arrive: _arrive, open: _open);

  testWidgets('windows light one by one until the facade is flame', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningVentanas.new, ready: false));

    await tester.pump();
    var now = 0;
    final lit = <int>[];
    for (final time in [330, 480, 630, 880]) {
      await tester.pump(Duration(milliseconds: time - now));
      now = time;
      final seen = await pixels(tester, _windows);
      lit.add(seen.where((color) => color == Colors.white).length);
    }
    expect(lit.first, 0);
    expect(lit.last, 9);
    expect(lit, orderedEquals([...lit]..sort()));
    expect(lit.toSet(), hasLength(4));

    await tester.pumpAndSettle();
    expect(
      await pixel(tester, const Offset(200, 146)),
      ManoColors.flame,
      reason: 'the facade glows',
    );
  });

  testWidgets('the windows open onto the app', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningVentanas.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 150));
    expect((await pixels(tester, _windows)).toSet(), {kApp});
    expect(await pixel(tester, const Offset(4, 4)), isNot(kApp));
  });
}
