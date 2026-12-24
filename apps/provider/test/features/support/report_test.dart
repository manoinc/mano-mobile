import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../../support/fake_session_repository.dart';
import '../../support/fake_support_desk.dart';
import '../../support/pump_app.dart';
import '../../support/fake_reviews.dart';

SessionRepository _signedIn() =>
    FakeSessionRepository(onRestore: () async => Ok(fakeSession()));

Future<void> _sendReport(WidgetTester tester) async {
  await tester.tap(find.text('Acoso o insultos'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Enviar reporte'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a conversation can be reported', (tester) async {
    final desk = FakeSupportDesk(tickets: [fakeTicket()]);
    await pumpRouterAt(
      tester,
      '/inbox/conv-1',
      session: _signedIn(),
      overrides: [supportDeskProvider.overrideWithValue(desk)],
    );

    await tester.tap(find.byTooltip('Reportar'));
    await tester.pumpAndSettle();
    await _sendReport(tester);

    expect(desk.drafts.single.kind, SupportTicketKind.queja);
    expect(desk.drafts.single.description, contains('Conversación: conv-1'));
    expect(find.text('Recibimos tu reporte'), findsOneWidget);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.byType(ManoReportSheet), findsNothing);
  });

  testWidgets('a review I received can be reported', (tester) async {
    final desk = FakeSupportDesk(tickets: [fakeTicket()]);
    await pumpRouterAt(
      tester,
      '/profile/reviews',
      session: _signedIn(),
      overrides: [
        supportDeskProvider.overrideWithValue(desk),
        reviewRepositoryProvider.overrideWithValue(
          FakeReviews(
            rating: const RatingSummary(average: 4, count: 1),
            pages: {
              null: ReviewPage(items: [FakeReviews.review('a', name: 'Laura')]),
            },
          ),
        ),
      ],
    );

    await tester.tap(find.byTooltip('Reportar reseña'));
    await tester.pumpAndSettle();
    await _sendReport(tester);

    expect(desk.drafts.single.subject, 'Reporte de reseña: Laura');
  });
}
