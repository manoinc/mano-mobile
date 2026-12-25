import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 900);

void main() {
  openingContract(
    ManoOpeningLlave.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 550),
  );

  testWidgets('the key goes in from below, then turns a quarter', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningLlave.new, ready: false));
    // On the key's shaft below the lock, then on it beside the lock.
    const points = [Offset(200, 460), Offset(235, 418)];

    await playTo(tester, const Duration(milliseconds: 540));
    expect(await pixels(tester, points), [ManoColors.ink, ManoColors.flame]);

    await tester.pumpAndSettle();
    expect(await pixels(tester, points), [ManoColors.flame, ManoColors.ink]);
  });

  testWidgets('the screen parts from the middle like double doors', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningLlave.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 260));

    final [middle, left, right] = await pixels(tester, const [
      Offset(200, 600),
      Offset(20, 600),
      Offset(380, 600),
    ]);
    expect(middle, kApp);
    for (final leaf in [left, right]) {
      expect(leaf.r, greaterThan(leaf.g), reason: 'still flame');
    }
  });
}
