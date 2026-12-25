import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import '../openings/arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 750);

void main() {
  openingContract(
    ManoOpeningMirilla.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 700),
  );

  testWidgets('a dark glass opens in the door and waits for the app', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningMirilla.new, ready: false));
    await tester.pumpAndSettle();
    expect(await pixel(tester, const Offset(200, 400)), ManoColors.ink);
  });

  testWidgets('the whole app is small and blurred behind the glass', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(
      host(
        ManoOpeningMirilla.new,
        // Only the app's left edge is black, far outside the lens at full size.
        child: const ColoredBox(
          color: kApp,
          child: Align(
            alignment: Alignment.centerLeft,
            child: ColoredBox(
              color: Colors.black,
              child: SizedBox(width: 100, height: 800),
            ),
          ),
        ),
      ),
    );
    await playOpen(tester, _arrive, const Duration(milliseconds: 220));

    final [left, right, ground] = await pixels(tester, const [
      Offset(188, 400),
      Offset(206, 400),
      Offset(30, 600),
    ]);
    expect(left.g, lessThan(right.g - 0.1), reason: 'the app, seen small');
    expect(left.g, greaterThan(0.05), reason: 'blurred, not black');
    expect(ground, ManoColors.flame);
  });

  testWidgets('the circle grows until the app is in focus', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningMirilla.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 440));

    final [middle, corner] = await pixels(tester, const [
      Offset(200, 480),
      Offset(4, 4),
    ]);
    expect(middle.g, greaterThan(middle.r), reason: 'the app');
    expect(corner, ManoColors.flame, reason: 'outside the circle');
  });
}
