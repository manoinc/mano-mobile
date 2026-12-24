import 'package:flutter/material.dart';

import '../theme/mano_theme.dart';
import 'mano_choice_chip.dart';
import 'mano_notice.dart';
import 'mano_prompt_sheet.dart';
import 'mano_text_field.dart';

/// Reports a person or something they wrote: one reason, an optional comment, thanks.
class ManoReportSheet extends StatefulWidget {
  const ManoReportSheet({
    required this.title,
    required this.reasons,
    required this.onSubmit,
    required this.onClose,
    this.busy = false,
    this.done = false,
    this.error,
    super.key,
  });

  final String title;
  final List<String> reasons;
  final void Function(String reason, String comment) onSubmit;
  final VoidCallback onClose;
  final bool busy;

  /// Swaps the form for the thank-you.
  final bool done;

  /// Why the last send failed.
  final String? error;

  @override
  State<ManoReportSheet> createState() => _ManoReportSheetState();
}

class _ManoReportSheetState extends State<ManoReportSheet> {
  final _comment = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.done) {
      return ManoPromptSheet(
        title: 'Recibimos tu reporte',
        message: 'Nuestro equipo lo va a revisar. Gracias por avisarnos.',
        primaryLabel: 'Listo',
        onPrimary: widget.onClose,
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ManoPromptSheet(
        title: widget.title,
        message: 'Cuéntanos qué pasó y lo revisamos.',
        primaryLabel: 'Enviar reporte',
        busy: widget.busy,
        onPrimary: switch (_reason) {
          final reason? => () => widget.onSubmit(reason, _comment.text),
          null => null,
        },
        onClose: widget.busy ? null : widget.onClose,
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: ManoSpacing.sm,
              runSpacing: ManoSpacing.sm,
              children: [
                for (final reason in widget.reasons)
                  ManoChoiceChip(
                    label: reason,
                    selected: reason == _reason,
                    onTap: () => setState(() => _reason = reason),
                  ),
              ],
            ),
            const SizedBox(height: ManoSpacing.lg),
            ManoTextField(
              label: 'Comentario (opcional)',
              controller: _comment,
              enabled: !widget.busy,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 5,
            ),
            if (widget.error case final error?) ...[
              const SizedBox(height: ManoSpacing.md),
              ManoNotice(message: error, tone: ManoNoticeTone.error),
            ],
          ],
        ),
      ),
    );
  }
}
