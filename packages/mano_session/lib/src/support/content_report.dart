import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_domain/mano_domain.dart';

import 'support_desk_provider.dart';

/// Why something is reported; both apps offer the same reasons.
const reportReasons = [
  'Acoso o insultos',
  'Contenido inapropiado',
  'Posible estafa',
  'Otro motivo',
];

/// The conversation, review or profile being reported, named for Mano's staff.
final class ReportTarget {
  const ReportTarget.conversation({
    required String id,
    required Party participant,
  }) : this._('conversación', participant, id: 'Conversación: $id');

  ReportTarget.review(Review review)
    : this._(
        'reseña',
        review.reviewer,
        id: 'Reseña: ${review.id}',
        text: review.text,
      );

  const ReportTarget.profile(Party party) : this._('perfil', party);

  const ReportTarget._(this._kind, this._party, {this.id, this.text = ''});

  final String _kind;
  final Party _party;
  final String? id;

  /// What was written, when that is what is reported.
  final String text;

  String get _name => _party.nameOr('usuario sin nombre');

  SupportTicketDraft draft({required String reason, String comment = ''}) {
    final note = comment.trim();
    return SupportTicketDraft(
      kind: SupportTicketKind.queja,
      subject: _clip('Reporte de $_kind: $_name', supportSubjectMaxLength),
      // What identifies the content goes before its text, so clipping never drops it.
      description: _clip(
        [
          'Motivo: $reason',
          if (note.isNotEmpty) 'Comentario: ${_clip(note, 1000)}',
          ?id,
          'Usuario: $_name (${_party.id})',
          if (text.isNotEmpty) 'Texto: $text',
        ].join('\n'),
        supportDescriptionMaxLength,
      ),
    );
  }
}

String _clip(String value, int length) {
  if (value.length <= length) return value;
  // Half an emoji is not valid text, so a cut one goes whole.
  final split = value.codeUnitAt(length - 1) & 0xFC00 == 0xD800;
  return value.substring(0, split ? length - 1 : length);
}

typedef ReportContent = Future<DataFailure?> Function(
  ReportTarget target, {
  required String reason,
  String comment,
});

/// Files a report as a support ticket; resolves to the failure, or `null` once filed.
final reportContentProvider = Provider<ReportContent>(
  (ref) => (target, {required reason, comment = ''}) async {
    final result = await ref
        .read(supportDeskProvider)
        .submit(target.draft(reason: reason, comment: comment));
    if (result case Err(:final failure)) return failure;
    ref.invalidate(myTicketsProvider);
    return null;
  },
);
