// The phone draws the first frame of the opening, from images each app ships.
// If they drift from what Flutter paints next, the logo jumps or the screen flashes.

import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:mano_ui/src/brand/mano_doorway.dart';

/// Every still, with how many of its pixels make one logical pixel.
const _marks = {
  'android/app/src/main/res/drawable-xxxhdpi/android12splash.png': 4,
  'android/app/src/main/res/drawable-night-xxxhdpi/android12splash.png': 4,
  'android/app/src/main/res/drawable-xxxhdpi/splash.png': 4,
  'android/app/src/main/res/drawable-night-xxxhdpi/splash.png': 4,
  'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png': 3,
  'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImageDark@3x.png': 3,
};

const _grounds = [
  'android/app/src/main/res/drawable/background.png',
  'android/app/src/main/res/drawable-v21/background.png',
  'android/app/src/main/res/drawable-night/background.png',
  'android/app/src/main/res/drawable-night-v21/background.png',
  'ios/Runner/Assets.xcassets/LaunchBackground.imageset/background.png',
  'ios/Runner/Assets.xcassets/LaunchBackground.imageset/darkbackground.png',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const screen = Size(384, 832);
  final (left, right) = kManoWordmarkGlyphExtents.first;
  final firstFrame = const DoorCamera(
    screen: screen,
    letters: 0,
    open: 0,
  ).project(Rect.fromLTRB(left, 0, right, kManoWordmarkSize.height));

  for (final app in ['requester', 'provider']) {
    group('$app native splash', () {
      String path(String file) => '../../apps/$app/$file';

      for (final MapEntry(key: file, value: density) in _marks.entries) {
        test('$file is the m Flutter draws first', () async {
          final (:size, :ink, :colour) = await _read(path(file));

          expect(ink.width / density, closeTo(firstFrame.width, 1));
          expect(ink.height / density, closeTo(firstFrame.height, 1));
          expect(ink.center.dx, closeTo(size.width / 2, density / 2));
          expect(ink.center.dy, closeTo(size.height / 2, density / 2));
          expect(colour, const Color(0xFFFFFFFF));
        });
      }

      for (final file in _grounds) {
        test('$file is flame', () async {
          final (size: _, ink: _, :colour) = await _read(path(file));
          expect(colour, ManoColors.flame);
        });
      }

      for (final values in ['values-v31', 'values-night-v31']) {
        test('Android 12 $values puts it on flame', () {
          final styles = File(
            path('android/app/src/main/res/$values/styles.xml'),
          ).readAsStringSync().toLowerCase();
          expect(styles, contains('windowsplashscreenbackground">#ff4a1c<'));
        });
      }
    });
  }
}

/// A PNG's size, the bounds of its visible pixels, and the colour at their edge.
Future<({Size size, Rect ink, Color colour})> _read(String path) async {
  final codec = await instantiateImageCodec(File(path).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  final data = (await image.toByteData(
    format: ImageByteFormat.rawStraightRgba,
  ))!;

  Rect? ink;
  var colour = const Color(0x00000000);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final pixel = data.getUint32((y * image.width + x) * 4);
      final alpha = pixel & 0xFF;
      if (alpha < 128) continue;

      final here = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      ink = ink?.expandToInclude(here) ?? here;
      if (alpha == 255) colour = Color(0xFF000000 | pixel >> 8);
    }
  }
  return (
    size: Size(image.width.toDouble(), image.height.toDouble()),
    ink: ink ?? Rect.zero,
    colour: colour,
  );
}
