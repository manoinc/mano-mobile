import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../account/account_gate.dart';

/// Opens the report sheet for [target], headed [title]; a guest is asked for an account.
void showReportSheet(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required ReportTarget target,
}) {
  requireAccount(
    context,
    ref,
    reason: AccountReason.report,
    action: () => showManoSheet<void>(
      context: context,
      builder: (_) => _ReportSheet(title: title, target: target),
    ),
  );
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.title, required this.target});

  final String title;
  final ReportTarget target;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  bool _busy = false;
  bool _done = false;
  String? _error;

  Future<void> _send(String reason, String comment) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await ref.read(reportContentProvider)(
      widget.target,
      reason: reason,
      comment: comment,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _done = failure == null;
      _error = failure == null
          ? null
          : 'No pudimos enviar tu reporte. Intenta de nuevo.';
    });
  }

  @override
  Widget build(BuildContext context) => ManoReportSheet(
    title: widget.title,
    reasons: reportReasons,
    onSubmit: _send,
    onClose: () => Navigator.pop(context),
    busy: _busy,
    done: _done,
    error: _error,
  );
}
