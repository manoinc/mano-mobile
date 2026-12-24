import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_requester/config.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('notification toggles change the local preferences', (
    tester,
  ) async {
    final container = await pumpRouterAt(tester, '/profile/settings');

    expect(find.text('Configuración'), findsOneWidget);
    expect(find.byType(ManoToggleRow), findsNWidgets(4));
    await tester.tap(find.text('Promociones y novedades'));
    await tester.pumpAndSettle();

    expect(container.read(notificationPreferencesProvider).promotions, isTrue);
  });

  testWidgets('language is fixed to Español for now', (tester) async {
    await pumpRouterAt(tester, '/profile/settings');

    final row = tester.widget<ManoOptionRow>(
      find.widgetWithText(ManoOptionRow, 'Idioma'),
    );
    expect(row.detail, 'Español');
    expect(row.onPressed, isNull);
  });

  testWidgets('shows the app version', (tester) async {
    await pumpRouterAt(tester, '/profile/settings');

    await tester.scrollUntilVisible(
      find.text('Versión $requesterAppVersion'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Versión $requesterAppVersion'), findsOneWidget);
  });

  for (final (label, url) in [
    ('Términos y condiciones', 'https://manoapp.co/terminos'),
    ('Política de privacidad', 'https://manoapp.co/privacidad'),
  ]) {
    testWidgets('$label opens $url', (tester) async {
      final opened = <Uri>[];
      await pumpRouterAt(
        tester,
        '/profile/settings',
        overrides: [
          externalLinkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );

      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(opened, [Uri.parse(url)]);
    });
  }

  testWidgets('says so when nothing can open the link', (tester) async {
    await pumpRouterAt(
      tester,
      '/profile/settings',
      overrides: [
        externalLinkOpenerProvider.overrideWithValue((_) async => false),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Política de privacidad'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Política de privacidad'));
    await tester.pumpAndSettle();

    expect(find.text('No pudimos abrir el enlace.'), findsOneWidget);
  });

  testWidgets('Modo oscuro switches the app dark and saves it', (tester) async {
    final store = InMemoryAppearanceStore();
    final container = await pumpRouterAt(
      tester,
      '/profile/settings',
      overrides: [appearanceStoreProvider.overrideWithValue(store)],
    );

    await tester.tap(find.text('Modo oscuro'));
    await tester.pumpAndSettle();

    expect(container.read(darkModeProvider), isTrue);
    expect(await store.readDark(), isTrue);
  });
}
