import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1080);
const Duration _open = Duration(milliseconds: 450);

/// A grid over the middle of the screen, where the house stands.
final List<Offset> _grid = [
  for (var x = 40.5; x < 360; x += 8)
    for (var y = 200.5; y < 600; y += 8) Offset(x, y),
];

void main() {
  openingContract(ManoOpeningCasaIsometrica.new, arrive: _arrive, open: _open);

  testWidgets('rooms pop in one by one, then close back into the m', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningCasaIsometrica.new, ready: false));
    final still = await pixels(tester, _grid);

    await tester.pump();
    var now = 0;
    final built = <int>[];
    for (final time in [330, 430, 530, 700]) {
      await tester.pump(Duration(milliseconds: time - now));
      now = time;
      final seen = await pixels(tester, _grid);
      built.add(seen.where((color) => color != ManoColors.flame).length);
    }
    expect(built, orderedEquals([...built]..sort()));
    expect(built.toSet(), hasLength(4), reason: 'each beat adds a room');

    await tester.pumpAndSettle();
    expect(await pixels(tester, _grid), still);
  });
}
