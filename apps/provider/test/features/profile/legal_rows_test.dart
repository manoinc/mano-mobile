import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';

import '../../support/pump_app.dart';
import '../services/services_fakes.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    find.text(label),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  // Clear of the bottom bar, which floats over the list's last rows.
  await tester.drag(find.byType(ListView).first, const Offset(0, -200));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  for (final (label, url) in [
    ('Términos y condiciones', 'https://manoapp.co/terminos'),
    ('Política de privacidad', 'https://manoapp.co/privacidad'),
  ]) {
    testWidgets('Perfil: $label opens $url', (tester) async {
      final opened = <Uri>[];
      await pumpRouterAt(
        tester,
        '/profile',
        overrides: [
          serviceCatalogProvider.overrideWithValue(FakeServiceCatalog()),
          externalLinkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );

      await _tap(tester, label);

      expect(opened, [Uri.parse(url)]);
    });
  }

  testWidgets('says so when nothing can open the link', (tester) async {
    await pumpRouterAt(
      tester,
      '/profile',
      overrides: [
        serviceCatalogProvider.overrideWithValue(FakeServiceCatalog()),
        externalLinkOpenerProvider.overrideWithValue((_) async => false),
      ],
    );

    await _tap(tester, 'Términos y condiciones');

    expect(find.text('No pudimos abrir el enlace.'), findsOneWidget);
  });
}
