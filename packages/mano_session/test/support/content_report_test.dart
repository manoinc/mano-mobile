import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_session/mano_session.dart';

final class _Desk implements SupportDesk {
  _Desk({this.failure});

  final DataFailure? failure;
  final filed = <SupportTicketDraft>[];
  final _mock = MockSupportDesk();

  @override
  Future<Result<SupportTicket, DataFailure>> submit(
    SupportTicketDraft draft,
  ) async {
    filed.add(draft);
    return switch (failure) {
      final failure? => Err(failure),
      null => _mock.submit(draft),
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _ana = Party(id: 'w-1', displayName: 'Ana Gómez', photoUrl: '');

Review _review({String text = 'Pésimo', Party reviewer = _ana}) => Review(
  id: 'r-1',
  reviewer: reviewer,
  stars: 1,
  date: DateTime(2026, 11, 3),
  text: text,
);

void main() {
  test('a report is filed as a queja naming who and what', () async {
    final desk = _Desk();
    final c = ProviderContainer.test(
      overrides: [supportDeskProvider.overrideWithValue(desk)],
    );

    final failure = await c.read(reportContentProvider)(
      ReportTarget.review(_review()),
      reason: 'Acoso o insultos',
      comment: ' Me insultó. ',
    );

    expect(failure, isNull);
    final draft = desk.filed.single;
    expect(draft.kind, SupportTicketKind.queja);
    expect(draft.subject, 'Reporte de reseña: Ana Gómez');
    expect(
      draft.description,
      'Motivo: Acoso o insultos\n'
      'Comentario: Me insultó.\n'
      'Reseña: r-1\n'
      'Usuario: Ana Gómez (w-1)\n'
      'Texto: Pésimo',
    );
  });

  test('a conversation and a profile are named by their ids', () {
    expect(
      const ReportTarget.conversation(
        id: 'conv-1',
        participant: _ana,
      ).draft(reason: 'Otro motivo').description,
      'Motivo: Otro motivo\nConversación: conv-1\nUsuario: Ana Gómez (w-1)',
    );
    expect(
      const ReportTarget.profile(_ana).draft(reason: 'Otro motivo').subject,
      'Reporte de perfil: Ana Gómez',
    );
  });

  test('someone without a name is still identified', () {
    final draft = ReportTarget.review(
      _review(
        reviewer: const Party(id: 'c-9', displayName: '', photoUrl: ''),
      ),
    ).draft(reason: 'Otro motivo');

    expect(draft.subject, 'Reporte de reseña: usuario sin nombre');
    expect(draft.description, contains('usuario sin nombre (c-9)'));
  });

  test('a long report still fits a ticket, its ids kept', () {
    final draft = ReportTarget.review(_review(text: 'a' * 3000))
        .draft(reason: 'Otro motivo', comment: 'b' * 400);

    expect(draft.isValid, isTrue);
    expect(draft.description, contains('Reseña: r-1'));
  });

  test('clipping never cuts an emoji in half', () {
    for (final padding in ['', 'a']) {
      final description = ReportTarget.review(
        _review(text: '$padding${'😡' * 1500}'),
      ).draft(reason: 'Otro motivo').description;

      expect(
        description.runes.where((r) => r >= 0xD800 && r <= 0xDFFF),
        isEmpty,
      );
    }
  });

  test('a refused report returns the failure', () async {
    final c = ProviderContainer.test(
      overrides: [
        supportDeskProvider.overrideWithValue(
          _Desk(failure: const DataUnavailable()),
        ),
      ],
    );

    expect(
      await c.read(reportContentProvider)(
        const ReportTarget.profile(_ana),
        reason: 'Otro motivo',
      ),
      isA<DataUnavailable>(),
    );
  });
}
