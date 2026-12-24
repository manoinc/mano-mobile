import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../../support/fake_session_repository.dart';
import '../../support/fake_support_desk.dart';
import '../../support/pump_app.dart';
import '../provider_profile/provider_profile_fakes.dart';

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

  group('a professional', () {
    final overrides = [
      providerDirectoryProvider.overrideWithValue(FakeDirectory()),
      reviewRepositoryProvider.overrideWithValue(FakeReviews()),
    ];

    testWidgets('has a profile that can be reported', (tester) async {
      final desk = FakeSupportDesk(tickets: [fakeTicket()]);
      await pumpRouterAt(
        tester,
        '/provider/w1',
        session: _signedIn(),
        overrides: [...overrides, supportDeskProvider.overrideWithValue(desk)],
      );

      await tester.tap(find.byTooltip('Reportar'));
      await tester.pumpAndSettle();
      await _sendReport(tester);

      expect(desk.drafts.single.subject, 'Reporte de perfil: Ana Gómez');
    });

    testWidgets('has reviews that can be reported', (tester) async {
      final desk = FakeSupportDesk(tickets: [fakeTicket()]);
      await pumpRouterAt(
        tester,
        '/provider/w1/reviews',
        session: _signedIn(),
        overrides: [...overrides, supportDeskProvider.overrideWithValue(desk)],
      );

      await tester.tap(find.byTooltip('Reportar reseña').first);
      await tester.pumpAndSettle();
      await _sendReport(tester);

      expect(desk.drafts.single.description, contains('Reseña: '));
    });

    testWidgets('a guest is asked for an account first', (tester) async {
      await pumpRouterAt(tester, '/provider/w1', overrides: overrides);

      await tester.tap(find.byTooltip('Reportar'));
      await tester.pumpAndSettle();

      expect(find.byType(ManoAccountNeededSheet), findsOneWidget);
      expect(find.byType(ManoReportSheet), findsNothing);
    });
  });

  testWidgets('a failed report says so and can be sent again', (tester) async {
    await pumpRouterAt(
      tester,
      '/inbox/conv-1',
      session: _signedIn(),
      overrides: [supportDeskProvider.overrideWithValue(_DownDesk())],
    );

    await tester.tap(find.byTooltip('Reportar'));
    await tester.pumpAndSettle();
    await _sendReport(tester);

    expect(
      find.text('No pudimos enviar tu reporte. Intenta de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('Enviar reporte'), findsOneWidget);
  });
}

final class _DownDesk extends FakeSupportDesk {
  @override
  Future<Result<SupportTicket, DataFailure>> submit(
    SupportTicketDraft draft,
  ) async => const Err(DataUnavailable());
}
