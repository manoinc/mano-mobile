import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 650);

/// A line of ground above the `m`, where only a wave can draw.
final List<Offset> _above = [
  for (var y = 40; y < 340; y++) Offset(200, y + .5),
];

void main() {
  openingContract(
    ManoOpeningOndas.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 750),
  );

  testWidgets('the first knock sends dots out, and they leave', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningOndas.new, ready: false));
    Future<bool> quiet() async =>
        (await pixels(tester, _above)).every((c) => c == ManoColors.flame);

    expect(await quiet(), isTrue);
    await playTo(tester, const Duration(milliseconds: 400));
    expect(await quiet(), isFalse);
    await tester.pumpAndSettle();
    expect(await quiet(), isTrue);
  });

  testWidgets('the second wave clears the flame from the door out', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningOndas.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 420));
    expect(await pixels(tester, [const Offset(200, 420), const Offset(4, 4)]), [
      kApp,
      ManoColors.flame,
    ]);
  });
}
