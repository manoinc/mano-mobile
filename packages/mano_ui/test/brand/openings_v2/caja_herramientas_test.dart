import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1100);
const Duration _open = Duration(milliseconds: 450);

/// Where the tools hang in the air, above anything the `m` or the box covers.
final List<Offset> _air = [
  for (var x = 40.5; x < 360; x += 6)
    for (var y = 240.5; y < 340; y += 6) Offset(x, y),
];
final List<Offset> _mark = [
  for (var x = 140.5; x < 260; x += 4)
    for (var y = 360.5; y < 440; y += 4) Offset(x, y),
];

void main() {
  openingContract(
    ManoOpeningCajaHerramientas.new,
    arrive: _arrive,
    open: _open,
  );

  testWidgets('tools pop out of the box and line up into the m', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(
      host(ManoOpeningCajaHerramientas.new, ready: false),
    );
    final still = await pixels(tester, _mark);
    expect((await pixels(tester, _air)).toSet(), {ManoColors.flame});

    await playTo(tester, const Duration(milliseconds: 255));
    expect(await pixels(tester, _mark), isNot(still), reason: 'a box now');
    expect((await pixels(tester, _air)).toSet(), {ManoColors.flame});

    await tester.pump(const Duration(milliseconds: 465));
    expect(await pixels(tester, _air), contains(isNot(ManoColors.flame)));

    await tester.pumpAndSettle();
    expect((await pixels(tester, _air)).toSet(), {ManoColors.flame});
    expect(await pixels(tester, _mark), still);
  });
}
