import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

import 'stage_contract.dart';

Widget _cortina({
  required Widget child,
  required bool animate,
  required bool ready,
  String? descriptor,
  VoidCallback? onFirstFrame,
}) => ManoOpeningCortina(
  animate: animate,
  ready: ready,
  descriptor: descriptor,
  onFirstFrame: onFirstFrame,
  child: child,
);

void main() {
  openingContract(_cortina, total: const Duration(milliseconds: 950));

  // Half way through the lift, give or take a frame.
  const midLift = 600 + 175;

  testWidgets('lifts off the bottom of the page, word and all', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_cortina));
    await tester.pump();
    await play(tester, midLift);

    final lifting = await frame(tester);
    expect(lifting.at(5, 5), ManoColors.flame);
    expect(lifting.at(5, phone.height - 5), appColor);

    final middle = Rect.fromCenter(
      center: phone.center(Offset.zero),
      width: 300,
      height: 40,
    );
    expect(lifting.has(Colors.white, middle), isFalse, reason: 'word left too');
  });

  testWidgets('opens from the middle for the provider', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_cortina, descriptor: 'Profesionales'));
    await tester.pump();
    await play(tester, midLift);

    final opening = await frame(tester);
    expect(opening.at(5, 5), ManoColors.flame);
    expect(opening.at(5, phone.height / 2 + 40), appColor);
    expect(opening.at(5, phone.height - 5), ManoColors.flame);
  });
}
