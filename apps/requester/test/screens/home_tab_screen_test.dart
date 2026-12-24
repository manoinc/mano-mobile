import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_requester/screens/home_tab_screen.dart';
import 'package:mano_requester/shell/app_router.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../features/explore/fake_service_catalog.dart';
import '../support/fake_session_repository.dart';
import '../support/pump_app.dart';

Future<void> _host(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        serviceCatalogProvider.overrideWithValue(FakeServiceCatalog()),
        sessionRepositoryProvider.overrideWithValue(
          FakeSessionRepository(onRestore: () async => Ok(fakeSession())),
        ),
      ],
      child: MaterialApp(theme: ManoTheme.light(), home: const HomeTabScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _hostRouted(
  WidgetTester tester, [
  FakeServiceCatalog? catalog,
]) => pumpRouterAt(
  tester,
  '/home',
  overrides: [
    serviceCatalogProvider.overrideWithValue(catalog ?? FakeServiceCatalog()),
  ],
);

Map<String, String> _query(ProviderContainer container) =>
    container.read(requesterRouterProvider).state.uri.queryParameters;

void main() {
  testWidgets('greets the signed-in user by name', (tester) async {
    await _host(tester);

    expect(find.text('Hola, mano-test'), findsOneWidget);
  });

  testWidgets('renders every category label', (tester) async {
    await _host(tester);

    expect(find.text('Limpieza'), findsWidgets);
    expect(find.text('Plomería'), findsWidgets);
  });

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }

  testWidgets('shows a rail per category the catalog serves', (tester) async {
    await _host(tester);

    expect(find.byType(ManoSectionHeader), findsNWidgets(2));
    expect(find.text('Limpieza profunda'), findsOneWidget);
    expect(find.text('Reparación de fugas'), findsOneWidget);
  });

  testWidgets('invents no professionals, ratings or prices', (tester) async {
    await _host(tester);

    expect(find.byType(ManoAvatar), findsNothing);
    expect(find.text('Mejor calificados'), findsNothing);
    expect(find.textContaining('COP'), findsNothing);
  });

  testWidgets('an empty catalog says so', (tester) async {
    await _hostRouted(tester, FakeServiceCatalog(services: const []));

    expect(
      find.text('Todavía no hay servicios disponibles. Vuelve pronto.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed catalog offers another try', (tester) async {
    final catalog = FakeServiceCatalog()..searchError = StateError('down');
    await _hostRouted(tester, catalog);
    expect(find.text('No pudimos cargar los servicios.'), findsOneWidget);

    catalog.searchError = null;
    await tester.ensureVisible(find.text('Reintentar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Limpieza profunda'), findsOneWidget);
  });

  testWidgets('a category rail header opens search filtered to it', (
    tester,
  ) async {
    final container = await _hostRouted(tester);

    final header = find.widgetWithText(ManoSectionHeader, 'Plomería');
    await scrollTo(tester, header);
    await tester.ensureVisible(header);
    await tester.pumpAndSettle();
    await tester.tap(header);
    await tester.pumpAndSettle();

    expect(routerPath(container), '/home/search');
    expect(_query(container)['category'], 'plumbing');
  });

  testWidgets('a nameless guest still gets a greeting', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceCatalogProvider.overrideWithValue(FakeServiceCatalog()),
        ],
        child: MaterialApp(
          theme: ManoTheme.light(),
          home: const HomeTabScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hola'), findsOneWidget);
  });

  testWidgets('an email-only account is greeted with plain Hola', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceCatalogProvider.overrideWithValue(FakeServiceCatalog()),
          sessionRepositoryProvider.overrideWithValue(
            FakeSessionRepository(
              onRestore: () async => Ok(
                Session(
                  user: const AuthenticatedUser(
                    subject: 'user-1',
                    email: 'e2e-req@mano.test',
                    roles: {ManoRole.requester},
                  ),
                  accessToken: 'access-1',
                  expiresAt: DateTime.now().add(const Duration(minutes: 5)),
                ),
              ),
            ),
          ),
        ],
        child: MaterialApp(
          theme: ManoTheme.light(),
          home: const HomeTabScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('@'), findsNothing);
    expect(find.text('Hola'), findsOneWidget);
  });

  testWidgets('tapping a category opens search filtered to it', (tester) async {
    final container = await _hostRouted(tester);

    await tester.tap(find.byType(ManoCategoryChip).first);
    await tester.pumpAndSettle();

    expect(routerPath(container), '/home/search');
    expect(_query(container)['category'], 'cleaning');
  });

  testWidgets('"Ver todo" opens search with no filter', (tester) async {
    final container = await _hostRouted(tester);

    await tester.tap(find.text('Ver todo'));
    await tester.pumpAndSettle();

    expect(routerPath(container), '/home/search');
    expect(_query(container), isEmpty);
  });

  testWidgets('the search pill opens search', (tester) async {
    final container = await _hostRouted(tester);

    await tester.tap(find.byType(ManoSearchPill));
    await tester.pumpAndSettle();

    expect(routerPath(container), '/home/search');
  });

  testWidgets('the address pill opens the saved addresses', (tester) async {
    final container = await _hostRouted(tester);
    expect(find.text('Agrega tu dirección'), findsOneWidget);

    await tester.tap(find.byType(ManoAddressPill));
    await tester.pumpAndSettle();

    expect(routerPath(container), '/home/addresses');
    expect(find.text('Direcciones guardadas'), findsOneWidget);
  });

  testWidgets('the address pill shows the default address', (tester) async {
    final container = await _hostRouted(tester);
    await container
        .read(addressBookActionsProvider.notifier)
        .add(const SavedAddress(label: 'Casa', line: 'Calle 45 # 12-30'));
    await tester.pumpAndSettle();

    expect(find.text('Casa · Calle 45 # 12-30'), findsOneWidget);
  });

  testWidgets('tapping a service opens its page', (tester) async {
    final container = await _hostRouted(tester);

    final tile = find.text('Reparación de fugas');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(routerPath(container), '/home/service/s2');
  });
}
