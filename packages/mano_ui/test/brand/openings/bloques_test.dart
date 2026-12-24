import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'stage_contract.dart';

Widget _bloques({
  required Widget child,
  required bool animate,
  required bool ready,
  String? descriptor,
  VoidCallback? onFirstFrame,
}) => ManoOpeningBloques(
  animate: animate,
  ready: ready,
  descriptor: descriptor,
  onFirstFrame: onFirstFrame,
  child: child,
);

void main() {
  openingContract(_bloques, total: const Duration(milliseconds: 1300));

  final centre = phone.center(Offset.zero);

  // The m is 64 high and centred until the letters come, its door mid-foot.
  final doorway = Rect.fromCenter(
    center: centre + const Offset(0, 21),
    width: 16,
    height: 14,
  );

  testWidgets('takes the door out, then sets it back', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_bloques));
    await tester.pump();
    expect((await frame(tester)).has(Colors.white, doorway), isTrue);

    await play(tester, 175);
    expect((await frame(tester)).has(Colors.white, doorway), isFalse);

    await play(tester, 85);
    expect((await frame(tester)).has(Colors.white, doorway), isTrue);
  });

  testWidgets('lowers each letter from above the line', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_bloques));
    await tester.pump();
    await play(tester, 300);

    // Right of the m and above its shoulders: only a letter on its way down.
    final above = Rect.fromLTRB(centre.dx, centre.dy - 56, 380, centre.dy - 33);
    final flying = await frame(tester);
    var seen = false;
    for (var y = above.top; y < above.bottom && !seen; y++) {
      for (var x = above.left; x < above.right && !seen; x++) {
        seen = flying.at(x, y) != ManoColors.flame;
      }
    }
    expect(seen, isTrue);
  });

  testWidgets('works on a clay line, cleared away once the word stands', (
    tester,
  ) async {
    usePhone(tester);
    final below = Rect.fromLTRB(0, centre.dy + 32, 384, centre.dy + 100);
    await tester.pumpWidget(host(_bloques, ready: false));
    await tester.pump();
    await play(tester, 600);
    expect((await frame(tester)).has(ManoColors.clay, below), isTrue);

    await tester.pumpAndSettle();
    expect((await frame(tester)).has(ManoColors.clay, below), isFalse);
  });

  testWidgets('leaves the provider the line, under Profesionales', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(
      host(_bloques, ready: false, descriptor: 'Profesionales'),
    );
    await tester.pumpAndSettle();

    final text = tester.getRect(find.text('Profesionales'));
    final under = Rect.fromLTRB(40, text.bottom, 340, text.bottom + 24);
    expect((await frame(tester)).has(ManoColors.clay, under), isTrue);
  });
}
