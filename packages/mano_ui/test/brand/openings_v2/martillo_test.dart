import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 720);

/// Just above the foot of each leg, once leaned in: ground while it is lifted.
const Offset _leftFoot = Offset(135.5, 447.5);
const Offset _rightFoot = Offset(264.5, 447.5);

void main() {
  openingContract(
    ManoOpeningMartillo.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 640),
  );

  testWidgets('each tap settles one leg', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningMartillo.new, ready: false));
    Future<List<bool>> down() async => [
      for (final c in await pixels(tester, [_leftFoot, _rightFoot]))
        c == Colors.white,
    ];

    await playTo(tester, const Duration(milliseconds: 280));
    expect(await down(), [false, false], reason: 'both loose');
    await tester.pump(const Duration(milliseconds: 120));
    expect(await down(), [true, false], reason: 'one tap');
    await tester.pump(const Duration(milliseconds: 230));
    expect(await down(), [true, true], reason: 'two taps');
    await tester.pumpAndSettle();
  });

  testWidgets('the third tap opens the door', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningMartillo.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 420));
    final [door, corner] = await pixels(tester, [
      const Offset(200, 415),
      const Offset(4, 4),
    ]);
    expect(door.g, greaterThan(door.r), reason: 'the app, not the door');
    expect(corner, isNot(kApp), reason: 'not through it yet');
  });
}
