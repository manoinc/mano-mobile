import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 850);

void main() {
  openingContract(
    ManoOpeningOficios.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 500),
  );

  testWidgets('a new trade every 150 ms, then the m', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningOficios.new, ready: false));

    // The roller's end, the wrench's grip, the drop's belly and a plug's prong.
    const points = [
      Offset(160, 363),
      Offset(175, 434),
      Offset(173, 392),
      Offset(214, 352),
    ];
    const trades = {
      'roller': [true, false, false, true],
      'wrench': [false, true, false, true],
      'drop': [false, false, true, false],
      'plug': [false, false, false, true],
    };

    await playTo(tester, const Duration(milliseconds: 205));
    for (final MapEntry(key: name, value: filled) in trades.entries) {
      final seen = await pixels(tester, points);
      expect([for (final c in seen) c == Colors.white], filled, reason: name);
      await tester.pump(const Duration(milliseconds: 150));
    }

    await tester.pumpAndSettle();
    expect(await pixels(tester, [kLeg, points.first, points.last]), [
      Colors.white,
      ManoColors.flame,
      ManoColors.flame,
    ]);
  });
}
