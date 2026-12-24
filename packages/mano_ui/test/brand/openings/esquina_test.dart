import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 715);

/// The `m`'s left leg once the word is in the corner.
Offset get _cornerM =>
    const Offset(ManoLockup.inset, ManoLockup.inset) +
    const Offset(50, 200) *
        (ManoLockup.restingHeight / kManoWordmarkSize.height);

void main() {
  openingContract(
    ManoOpeningEsquina.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 435),
  );

  for (final (dark, palette) in [
    (false, ManoPalette.light),
    (true, ManoPalette.dark),
  ]) {
    testWidgets('flame drains into the m, leaving the page (dark: $dark)', (
      tester,
    ) async {
      useScreen(tester);
      await tester.pumpWidget(
        host(ManoOpeningEsquina.new, ready: false, dark: dark),
      );
      await playTo(tester, const Duration(milliseconds: 240));
      expect(await pixels(tester, [kGround, kLeg]), [
        palette.paper,
        palette.flame,
      ]);

      await tester.pumpAndSettle();
      expect(await pixel(tester, OpeningPoints.restingN), palette.flame);
    });
  }

  testWidgets('the word lands in the corner as the app fades up', (
    tester,
  ) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningEsquina.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 350));

    final [centre, corner, ground] = await pixels(tester, [
      OpeningPoints.restingN,
      _cornerM,
      kGround,
    ]);
    expect(corner.r, greaterThan(corner.g), reason: 'flame has arrived');
    expect(centre, ground, reason: 'and left the centre');
    expect(ground, isNot(ManoPalette.light.paper), reason: 'the app shows');
  });

  testWidgets('is the same film for the provider', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(
      host(ManoOpeningEsquina.new, ready: false, descriptor: 'Profesionales'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profesionales'), findsNothing);
  });

  testWidgets('the status bar turns with the page', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningEsquina.new, ready: false));
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });
}
