import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

Widget _host({VoidCallback? onDelete, bool busy = false, String? error}) =>
    MaterialApp(
      theme: ManoTheme.light(),
      home: Scaffold(
        body: ManoDeleteAccountSheet(
          onDelete: onDelete ?? () {},
          onClose: () {},
          busy: busy,
          error: error,
        ),
      ),
    );

void main() {
  testWidgets('says deleting is permanent before the one action', (
    tester,
  ) async {
    var deletions = 0;
    await tester.pumpWidget(_host(onDelete: () => deletions++));

    expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);
    expect(find.textContaining('permanente'), findsOneWidget);
    await tester.tap(find.text('Eliminar cuenta'));

    expect(deletions, 1);
  });

  testWidgets('while deleting it cannot be sent twice or closed', (
    tester,
  ) async {
    var deletions = 0;
    await tester.pumpWidget(_host(onDelete: () => deletions++, busy: true));

    await tester.tap(find.byType(ManoPrimaryButton));

    expect(deletions, 0);
    expect(
      tester.widget<ManoPromptSheet>(find.byType(ManoPromptSheet)).onClose,
      isNull,
    );
  });

  testWidgets('a failure is shown and the action stays', (tester) async {
    await tester.pumpWidget(_host(error: 'No pudimos eliminar tu cuenta.'));

    expect(find.text('No pudimos eliminar tu cuenta.'), findsOneWidget);
    expect(find.text('Eliminar cuenta'), findsOneWidget);
  });
}
