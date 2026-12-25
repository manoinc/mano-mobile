import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/openings_v2/hola_vecino/outline_morph.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 1090);

void main() {
  openingContract(
    ManoOpeningHolaVecino.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 450),
  );

  test('the morph starts on one outline and ends on the other', () {
    final from = Path()..addOval(const Rect.fromLTWH(0, 0, 40, 40));
    final to = Path()..addRect(const Rect.fromLTWH(100, 50, 20, 60));
    final morph = OutlineMorph(from, to);

    for (final (t, bounds) in [
      (0.0, from.getBounds()),
      (1.0, to.getBounds()),
      (0.5, const Rect.fromLTRB(50, 25, 80, 75)),
    ]) {
      final now = morph.at(t).getBounds();
      expect(now.left, closeTo(bounds.left, 2), reason: 'left at $t');
      expect(now.top, closeTo(bounds.top, 2), reason: 'top at $t');
      expect(now.right, closeTo(bounds.right, 2), reason: 'right at $t');
      expect(now.bottom, closeTo(bounds.bottom, 2), reason: 'bottom at $t');
    }
  });

  testWidgets('says hola where the m was, then is the m again', (tester) async {
    useScreen(tester);
    // Beside the m's place: only the greeting is this wide.
    final beside = [for (var y = 370; y < 430; y++) Offset(140, y + .5)];
    await tester.pumpWidget(host(ManoOpeningHolaVecino.new, ready: false));
    expect(await pixels(tester, beside), isNot(contains(Colors.white)));

    await playTo(tester, const Duration(milliseconds: 520));
    expect(await pixels(tester, beside), contains(Colors.white));

    await tester.pumpAndSettle();
    expect(await pixels(tester, beside), isNot(contains(Colors.white)));
    expect(await pixel(tester, kLeg), Colors.white);
    expect(await pixel(tester, const Offset(200, 425)), Colors.white);
  });

  testWidgets('the app comes through the door the o became', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningHolaVecino.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 330));
    expect(await pixel(tester, const Offset(200, 420)), kApp);
    await tester.pumpAndSettle();
  });
}
