import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

/// Eliminar cuenta, for people who have one.
class DeleteAccountRow extends ConsumerWidget {
  const DeleteAccountRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(hasAccountProvider)) return const SizedBox.shrink();
    return ManoOptionRow(
      icon: Icons.delete_outline,
      label: 'Eliminar cuenta',
      destructive: true,
      onPressed: () => showManoSheet<void>(
        context: context,
        builder: (_) => const _DeleteAccountSheet(),
      ),
    );
  }
}

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet();

  @override
  ConsumerState<_DeleteAccountSheet> createState() =>
      _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await ref.read(sessionProvider.notifier).deleteAccount();
    if (!mounted) return;
    if (failure == null) return Navigator.pop(context);
    setState(() {
      _busy = false;
      _error = 'No pudimos eliminar tu cuenta. Intenta de nuevo.';
    });
  }

  @override
  Widget build(BuildContext context) => ManoDeleteAccountSheet(
    onDelete: _delete,
    onClose: () => Navigator.pop(context),
    busy: _busy,
    error: _error,
  );
}
