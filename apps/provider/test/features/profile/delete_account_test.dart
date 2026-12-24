import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../../support/fake_session_repository.dart';
import '../../support/pump_app.dart';
import '../services/services_fakes.dart';

final class _Deletion implements AccountDeletion {
  _Deletion(this.result);

  Result<void, AuthFailure> result;

  @override
  Future<Result<void, AuthFailure>> deleteAccount() async => result;
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  AccountDeletion? deletion,
  bool signedIn = true,
}) async {
  tester.view.physicalSize = const Size(800, 4800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = await pumpRouterAt(
    tester,
    '/profile',
    session: FakeSessionRepository(
      onRestore: () async => Ok(signedIn ? fakeSession() : null),
    ),
    overrides: [
      serviceCatalogProvider.overrideWithValue(FakeServiceCatalog()),
      if (deletion != null) accountDeletionProvider.overrideWithValue(deletion),
    ],
  );
  await container.read(sessionProvider.future);
  await tester.pumpAndSettle();
  return container;
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(ManoPrimaryButton, 'Eliminar cuenta'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a guest has no account to delete', (tester) async {
    await _pump(tester, signedIn: false);

    expect(find.text('Eliminar cuenta'), findsNothing);
  });

  testWidgets('Eliminar cuenta asks first, then signs out', (tester) async {
    final container = await _pump(tester, deletion: _Deletion(const Ok(null)));

    await tester.tap(find.text('Eliminar cuenta'));
    await tester.pumpAndSettle();
    expect(find.byType(ManoDeleteAccountSheet), findsOneWidget);
    expect(container.read(sessionProvider).value, isA<SignedIn>());

    await _confirm(tester);

    expect(container.read(sessionProvider).value, isA<SignedOut>());
    expect(find.byType(ManoDeleteAccountSheet), findsNothing);
  });

  testWidgets('a failure keeps the sheet open to try again', (tester) async {
    final deletion = _Deletion(const Err(AuthUnavailable()));
    final container = await _pump(tester, deletion: deletion);

    await tester.tap(find.text('Eliminar cuenta'));
    await tester.pumpAndSettle();
    await _confirm(tester);

    expect(
      find.text('No pudimos eliminar tu cuenta. Intenta de nuevo.'),
      findsOneWidget,
    );
    expect(container.read(sessionProvider).value, isA<SignedIn>());

    deletion.result = const Ok(null);
    await _confirm(tester);

    expect(container.read(sessionProvider).value, isA<SignedOut>());
  });
}
