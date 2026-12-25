import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 800);

void main() {
  openingContract(
    ManoOpeningRendija.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 650),
  );

  /// The floor under the door's free edge, and off to each side of it.
  const beam = Offset(245, 480);
  const beside = [Offset(100, 480), Offset(380, 480)];

  testWidgets('light falls from the crack across the flame, and waits', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRendija.new, ready: false));
    expect(await pixel(tester, beam), ManoColors.flame);

    await tester.pumpAndSettle();
    final lit = await pixel(tester, beam);
    expect(lit.b, greaterThan(ManoColors.flame.b + 0.2), reason: 'sand on it');
    expect(await pixels(tester, beside), everyElement(ManoColors.flame));
  });

  testWidgets('the wedge widens into the app, the top last', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningRendija.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 290));

    final [floor, top] = await pixels(tester, const [
      Offset(200, 600),
      Offset(200, 40),
    ]);
    expect(floor.g, greaterThan(floor.r), reason: 'the app');
    expect(top, ManoColors.flame);
  });
}
