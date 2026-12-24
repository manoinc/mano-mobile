import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_ui/mano_ui.dart';

Widget _host({VoidCallback? onReport}) => MaterialApp(
  theme: ManoTheme.light(),
  home: Scaffold(
    body: ManoReviewTile(
      name: 'Laura Pérez',
      photoUrl: null,
      stars: 4,
      dateLabel: '3 nov',
      text: 'Muy puntual.',
      onReport: onReport,
    ),
  ),
);

void main() {
  testWidgets('offers to report the review only when it can', (tester) async {
    await tester.pumpWidget(_host());
    expect(find.byTooltip('Reportar reseña'), findsNothing);

    var reports = 0;
    await tester.pumpWidget(_host(onReport: () => reports++));
    await tester.tap(find.byTooltip('Reportar reseña'));

    expect(reports, 1);
  });
}
