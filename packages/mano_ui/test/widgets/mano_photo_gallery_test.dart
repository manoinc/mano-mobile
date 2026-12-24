import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: ManoTheme.light(),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('photo gallery shows one tile per photo and no more', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const ManoPhotoGallery(urls: ['a', 'b', 'c'])),
    );
    expect(find.byType(Image), findsNWidgets(3));
  });

  testWidgets('an expandable gallery opens the tapped photo full screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const ManoPhotoGallery(urls: ['a', 'b'], expandable: true)),
    );
    await tester.tap(find.bySemanticsLabel('Ver foto 2'));
    await tester.pumpAndSettle();
    expect(find.byType(ManoImageViewer), findsOneWidget);
  });

  testWidgets('photo gallery is empty without photos', (tester) async {
    await tester.pumpWidget(_host(const ManoPhotoGallery(urls: [])));
    expect(find.byType(Image), findsNothing);
  });
}
