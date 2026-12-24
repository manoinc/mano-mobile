import 'package:flutter/material.dart';

import 'mano_notice.dart';
import 'mano_prompt_sheet.dart';

/// Confirms erasing the account for good; stays open while it works and when it fails.
class ManoDeleteAccountSheet extends StatelessWidget {
  const ManoDeleteAccountSheet({
    required this.onDelete,
    required this.onClose,
    this.busy = false,
    this.error,
    super.key,
  });

  final VoidCallback onDelete;
  final VoidCallback onClose;

  /// Deleting now: the sheet can be neither sent again nor dismissed.
  final bool busy;

  /// Why the last try failed.
  final String? error;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: ManoPromptSheet(
      title: '¿Eliminar tu cuenta?',
      message:
          'Es permanente. Perderás el acceso a tu cuenta, tus trabajos y tus '
          'mensajes, y no podremos recuperarlos.',
      primaryLabel: 'Eliminar cuenta',
      onPrimary: onDelete,
      busy: busy,
      onClose: busy ? null : onClose,
      child: switch (error) {
        final error? => ManoNotice(message: error, tone: ManoNoticeTone.error),
        null => null,
      },
    ),
  );
}
