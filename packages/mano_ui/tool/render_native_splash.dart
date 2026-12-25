// Draws the native splash images from the logo's own paths, into both apps.
// Run with `flutter test tool/render_native_splash.dart` (dart:ui needs the engine).

import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

/// flutter_native_splash reads its sources as xxxhdpi.
const _density = 4;

void main() {
  test('render', () async {
    await _render('splash.png', side: 160);
    // Android 12's icon canvas; only its middle third is sure to show.
    await _render('splash_android12.png', side: 288);
  });
}

Future<void> _render(String name, {required int side}) async {
  final pixels = side * _density;
  final (left, right) = kManoWordmarkGlyphExtents.first;
  final recorder = PictureRecorder();

  Canvas(recorder)
    ..translate(pixels / 2, pixels / 2)
    ..scale(
      _density * ManoLockup.preferredOpeningHeight / kManoWordmarkSize.height,
    )
    ..translate(-(left + right) / 2, -kManoWordmarkSize.height / 2)
    ..drawPath(manoWordmarkM(), Paint()..color = const Color(0xFFFFFFFF));

  final image = await recorder.endRecording().toImage(pixels, pixels);
  final png = (await image.toByteData(format: ImageByteFormat.png))!;
  for (final app in ['requester', 'provider']) {
    File(
      '../../apps/$app/assets/brand/$name',
    ).writeAsBytesSync(png.buffer.asUint8List());
  }
}
