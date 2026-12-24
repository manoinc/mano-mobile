import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'arco/opening_contract.dart';

const Duration _arrive = Duration(milliseconds: 550);

/// Rows down the middle of the door and of the left leg, one pixel apart.
final List<Offset> _door = [
  for (var y = 400; y < 440; y++) Offset(200, y + .5),
];
final List<Offset> _leg = [for (var y = 400; y < 440; y++) Offset(159, y + .5)];

void main() {
  openingContract(
    ManoOpeningToc.new,
    arrive: _arrive,
    open: const Duration(milliseconds: 450),
  );

  /// Whether the door and the leg are off their first frame at each time.
  Future<List<(bool, bool)>> moved(
    WidgetTester tester,
    List<int> times, {
    String? descriptor,
  }) async {
    useScreen(tester);
    await tester.pumpWidget(
      host(ManoOpeningToc.new, ready: false, descriptor: descriptor),
    );
    final door = await pixels(tester, _door);
    final leg = await pixels(tester, _leg);

    await tester.pump();
    var now = 0;
    final seen = <(bool, bool)>[];
    for (final time in times) {
      await tester.pump(Duration(milliseconds: time - now));
      now = time;
      final doorNow = await pixels(tester, _door);
      final legNow = await pixels(tester, _leg);
      seen.add(('$doorNow' != '$door', '$legNow' != '$leg'));
    }
    return seen;
  }

  testWidgets('the requester hears two knocks on the door', (tester) async {
    expect(await moved(tester, [140, 200, 300, 380, 500]), [
      (false, false),
      (true, false),
      (false, false),
      (true, false),
      (false, false),
    ]);
  });

  testWidgets('the provider knocks with the whole m', (tester) async {
    final seen = await moved(tester, [
      140,
      200,
      300,
      380,
      500,
    ], descriptor: 'Profesionales');
    expect(seen, [
      (false, false),
      (true, true),
      (false, false),
      (true, true),
      (false, false),
    ]);
  });

  testWidgets('the door drops and the app comes through it', (tester) async {
    useScreen(tester);
    await tester.pumpWidget(host(ManoOpeningToc.new));
    await playOpen(tester, _arrive, const Duration(milliseconds: 300));

    final [middle, corner] = await pixels(tester, [
      const Offset(200, 420),
      const Offset(4, 4),
    ]);
    expect(middle.g, greaterThan(middle.r), reason: 'the app, not the door');
    expect(corner, isNot(kApp), reason: 'not through it yet');
  });
}
