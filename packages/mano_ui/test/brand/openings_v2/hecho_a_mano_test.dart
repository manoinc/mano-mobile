import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/openings_v2/hecho_a_mano/signature_path.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1100);

void main() {
  openingContract(
    ManoOpeningHechoAMano.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 450),
  );

  test('the signature is one stroke, from the m to the o', () {
    expect(signaturePath().computeMetrics(), hasLength(1));
    final bounds = signaturePath().getBounds();
    expect(bounds.left, lessThan(kManoWordmarkGlyphExtents.first.$2 / 2));
    expect(bounds.right, greaterThan(kManoWordmarkGlyphExtents.last.$1));
  });

  testWidgets('writes left to right, thin, then fills', (tester) async {
    useScreen(tester);
    // Rows across the m's left leg and the n's left stem.
    List<Offset> across(Offset at) => [
      for (var dx = -9; dx <= 9; dx++) at + Offset(dx.toDouble(), 0),
    ];
    Future<int> ink(Offset at) async =>
        (await pixels(tester, across(at))).where((c) => c.b > .5).length;

    await tester.pumpWidget(host(ManoOpeningHechoAMano.new, ready: false));
    await playTo(tester, const Duration(milliseconds: 420));
    expect(await ink(OpeningPoints.restingM), inInclusiveRange(1, 6));
    expect(await ink(OpeningPoints.restingN), 0);

    await tester.pump(const Duration(milliseconds: 400));
    expect(await ink(OpeningPoints.restingN), inInclusiveRange(1, 6));

    await tester.pumpAndSettle();
    expect(await ink(OpeningPoints.restingN), greaterThan(12));
  });

  testWidgets('the rubric under the word opens onto the app', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningHechoAMano.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 200));
    final column = await pixels(tester, [
      for (var y = 430; y < 520; y++) Offset(200, y + .5),
    ]);
    expect(column, contains(kApp));
    expect(await pixel(tester, const Offset(4, 4)), ManoColors.flame);
    await tester.pumpAndSettle();
  });
}
