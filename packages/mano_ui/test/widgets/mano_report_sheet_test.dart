import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

const _reasons = ['Acoso o insultos', 'Otro motivo'];

Widget _host({
  void Function(String reason, String comment)? onSubmit,
  VoidCallback? onClose,
  bool busy = false,
  bool done = false,
  String? error,
}) => MaterialApp(
  theme: ManoTheme.light(),
  home: Scaffold(
    body: ManoReportSheet(
      title: 'Reportar a Ana Gómez',
      reasons: _reasons,
      onSubmit: onSubmit ?? (_, _) {},
      onClose: onClose ?? () {},
      busy: busy,
      done: done,
      error: error,
    ),
  ),
);

ManoPrimaryButton _send(WidgetTester tester) =>
    tester.widget<ManoPrimaryButton>(find.byType(ManoPrimaryButton));

void main() {
  testWidgets('waits for a reason, then sends it with the comment', (
    tester,
  ) async {
    final sent = <(String, String)>[];
    await tester.pumpWidget(_host(onSubmit: (r, c) => sent.add((r, c))));

    expect(find.text('Reportar a Ana Gómez'), findsOneWidget);
    expect(_send(tester).onPressed, isNull);

    await tester.tap(find.text('Acoso o insultos'));
    await tester.enterText(find.byType(TextField), 'Me insultó.');
    await tester.pump();
    await tester.tap(find.text('Enviar reporte'));

    expect(sent, [('Acoso o insultos', 'Me insultó.')]);
  });

  testWidgets('only one reason is chosen at a time', (tester) async {
    await tester.pumpWidget(_host());

    await tester.tap(find.text('Acoso o insultos'));
    await tester.pump();
    await tester.tap(find.text('Otro motivo'));
    await tester.pump();

    final chosen = tester
        .widgetList<ManoChoiceChip>(find.byType(ManoChoiceChip))
        .where((chip) => chip.selected);
    expect(chosen.single.label, 'Otro motivo');
  });

  testWidgets('sending blocks the button; a failure says why', (tester) async {
    await tester.pumpWidget(_host(busy: true));
    expect(_send(tester).busy, isTrue);

    await tester.pumpWidget(_host(error: 'No pudimos enviar tu reporte.'));
    expect(find.text('No pudimos enviar tu reporte.'), findsOneWidget);
  });

  testWidgets('once sent it thanks, and Listo closes', (tester) async {
    var closed = 0;
    await tester.pumpWidget(_host(done: true, onClose: () => closed++));

    expect(find.text('Recibimos tu reporte'), findsOneWidget);
    await tester.tap(find.text('Listo'));

    expect(closed, 1);
  });
}
