import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/mano_doorway.dart';

const _screens = [Size(320, 640), Size(384, 832), Size(430, 932), Size(800, 600)];

void main() {
  test('the walkable part of the door really is door', () {
    final door = manoWordmarkDoor();
    final inside = DoorCamera.doorOpening.deflate(0.5);

    for (final corner in [
      inside.topLeft,
      inside.topRight,
      inside.bottomLeft,
      inside.bottomRight,
    ]) {
      expect(door.contains(corner), isTrue, reason: '$corner is outside');
    }
  });

  for (final screen in _screens) {
    group('on a $screen screen', () {
      test('starts with the m centred, 64 high', () {
        final m = DoorCamera(screen: screen, letters: 0, open: 0).project(
          Rect.fromLTRB(
            kManoWordmarkGlyphExtents.first.$1,
            0,
            kManoWordmarkGlyphExtents.first.$2,
            kManoWordmarkSize.height,
          ),
        );

        expect(m.center.dx, closeTo(screen.width / 2, 0.01));
        expect(m.center.dy, closeTo(screen.height / 2, 0.01));
        expect(m.height, closeTo(ManoLockup.preferredOpeningHeight, 0.01));
      });

      test('rests with the whole word centred and on screen', () {
        final word = DoorCamera(
          screen: screen,
          letters: 1,
          open: 0,
        ).project(Offset.zero & kManoWordmarkSize);

        expect(word.center.dx, closeTo(screen.width / 2, 0.01));
        expect(word.left, greaterThanOrEqualTo(ManoLockup.inset - 0.01));
      });

      test('makes room for each letter before it shows', () {
        for (var i = 1; i < kManoWordmarkGlyphs.length; i++) {
          final (left, right) = kManoWordmarkGlyphExtents[i];
          for (var step = 0; step <= 50; step++) {
            final letters = step / 50;
            if (ManoWordmark.glyphProgress(i, letters) < 0.25) continue;

            final letter = DoorCamera(
              screen: screen,
              letters: letters,
              open: 0,
            ).project(Rect.fromLTRB(left, 0, right, kManoWordmarkSize.height));
            expect(letter.right, lessThanOrEqualTo(screen.width));
          }
        }
      });

      test('ends with the door past every edge', () {
        final door = DoorCamera(
          screen: screen,
          letters: 1,
          open: 1,
        ).project(DoorCamera.doorOpening);

        expect(door.left, lessThanOrEqualTo(0.01));
        expect(door.top, lessThanOrEqualTo(0.01));
        expect(door.right, greaterThanOrEqualTo(screen.width - 0.01));
        expect(door.bottom, greaterThanOrEqualTo(screen.height - 0.01));
      });
    });
  }

  test('the camera only ever moves forward', () {
    var last = 0.0;
    for (var i = 0; i <= 20; i++) {
      final scale = DoorCamera(
        screen: const Size(384, 832),
        letters: 1,
        open: i / 20,
      ).scale;
      expect(scale, greaterThan(last));
      last = scale;
    }
  });

  test('survives a screen with no size yet', () {
    final camera = DoorCamera(screen: Size.zero, letters: 0, open: 0);
    expect(camera.scale.isFinite, isTrue);
    expect(camera.origin.isFinite, isTrue);
  });
}
