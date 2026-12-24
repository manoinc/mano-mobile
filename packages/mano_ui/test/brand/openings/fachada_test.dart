import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/openings/fachada/fachada_street.dart';

import 'stage_contract.dart';

Widget _fachada({
  required Widget child,
  required bool animate,
  required bool ready,
  String? descriptor,
  VoidCallback? onFirstFrame,
}) => ManoOpeningFachada(
  animate: animate,
  ready: ready,
  descriptor: descriptor,
  onFirstFrame: onFirstFrame,
  child: child,
);

void main() {
  openingContract(_fachada, total: const Duration(milliseconds: 1400));

  for (final screen in const [
    Size(320, 640),
    phone,
    Size(430, 932),
    Size(800, 600),
    Size(800, 1280),
  ]) {
    group('on a $screen screen', () {
      test('starts too close to the house to see its edges', () {
        final camera = StreetCamera(screen: screen, back: 0);
        final wall = camera.project(camera.home);

        expect(wall.left, lessThanOrEqualTo(0));
        expect(wall.right, greaterThanOrEqualTo(screen.width));
        // Its corners are round, so the straight wall has to clear the top.
        expect(wall.top + camera.corner, lessThanOrEqualTo(0));
      });

      test('ends with the house on a street of others, edge to edge', () {
        final camera = StreetCamera(screen: screen, back: 1);
        final home = camera.project(camera.home);
        expect(home.left, greaterThan(0));
        expect(home.right, lessThan(screen.width));
        expect(home.top, greaterThan(0));

        final street = [
          for (final house in camera.neighbours) camera.project(house),
        ];
        expect(street.any((house) => house.left <= 0), isTrue);
        expect(street.any((house) => house.right >= screen.width), isTrue);
      });
    });
  }

  testWidgets('pulls back until there is sky over the roofs', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_fachada, ready: false));
    await tester.pumpAndSettle();

    final street = await frame(tester);
    expect(street.at(5, 5), Colors.white);
    expect(
      street.has(ManoColors.flame, const Rect.fromLTRB(150, 400, 234, 500)),
      isTrue,
    );
  });

  testWidgets('shows no seam where the house meets the street', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_fachada));
    await tester.pump();
    await play(tester, 350);

    // Beside the m, down the wall and onto the pavement.
    final walking = await frame(tester);
    for (var y = 300.0; y < 600; y++) {
      expect(walking.at(60, y), ManoColors.flame, reason: 'at $y');
    }
  });

  testWidgets('lights more doors for the provider', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(host(_fachada, ready: false));
    await tester.pumpAndSettle();
    final one = await frame(tester);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      host(_fachada, ready: false, descriptor: 'Profesionales'),
    );
    await tester.pumpAndSettle();
    final several = await frame(tester);

    final camera = StreetCamera(screen: phone, back: 1);
    var lit = 0;
    for (final house in camera.neighbours) {
      final door = camera.project(camera.doorOf(house)).center;
      if (door.dx < 0 || door.dx >= phone.width) continue;
      if (one.at(door.dx, door.dy) != several.at(door.dx, door.dy)) lit++;
    }
    expect(lit, greaterThanOrEqualTo(2));
  });

  testWidgets('drops the street and brings the app down from above it', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(host(_fachada));
    await tester.pump();
    await play(tester, 800 + 300);

    final moving = await frame(tester);
    expect(moving.at(5, 5), appColor);
    expect(moving.at(5, phone.height - 5), isNot(appColor));
  });

  testWidgets('darkens the status bar once the sky is under it', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(host(_fachada, ready: false));
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });
}
