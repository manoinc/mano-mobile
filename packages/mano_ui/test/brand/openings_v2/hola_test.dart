import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1080);

/// A line across the fingers, well above the `m` and the fist.
final List<Offset> _fingers = [
  for (var x = 80; x < 320; x++) Offset(x + .5, 331),
];

void main() {
  openingContract(
    ManoOpeningHola.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 500),
  );

  /// How many separate white runs cross the line of the fingers.
  Future<int> fingers(WidgetTester tester) async {
    final row = await pixels(tester, _fingers);
    var runs = 0;
    for (var i = 1; i < row.length; i++) {
      if (row[i] == Colors.white && row[i - 1] != Colors.white) runs++;
    }
    return runs;
  }

  testWidgets('a fist knocks, four fingers wave, and the m comes back', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningHola.new, ready: false));
    final still = await pixels(tester, [kGround, kLeg]);

    await playTo(tester, const Duration(milliseconds: 280));
    expect(await fingers(tester), 0, reason: 'a fist');
    await tester.pump(const Duration(milliseconds: 280));
    expect(await fingers(tester), 4, reason: 'an open palm');
    await tester.pumpAndSettle();
    expect(await fingers(tester), 0);
    expect(await pixels(tester, [kGround, kLeg]), still);
  });

  testWidgets('the m opens like the door', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningHola.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 400));
    expect(await pixels(tester, [const Offset(200, 430)]), [kApp]);
  });
}
