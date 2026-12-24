import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

/// The terms and the privacy policy, opened in the browser.
class LegalRows extends ConsumerWidget {
  const LegalRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> open(Uri link) async {
      final messenger = ScaffoldMessenger.of(context);
      if (await ref.read(externalLinkOpenerProvider)(link)) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('No pudimos abrir el enlace.')),
        );
    }

    return Column(
      children: [
        ManoOptionRow(
          icon: Icons.description_outlined,
          label: 'Términos y condiciones',
          onPressed: () => open(LegalLinks.terms),
        ),
        Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
        ManoOptionRow(
          icon: Icons.privacy_tip_outlined,
          label: 'Política de privacidad',
          onPressed: () => open(LegalLinks.privacy),
        ),
      ],
    );
  }
}
