import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../../config.dart';
import 'delete_account.dart';
import 'legal_rows.dart';

/// Configuración: notification toggles, dark mode, language, terms and version.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPreferencesProvider);
    final notifier = ref.read(notificationPreferencesProvider.notifier);
    final theme = Theme.of(context);
    const gap = SizedBox(height: ManoSpacing.sm);

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(ManoSpacing.lg),
        children: [
          Text('Notificaciones', style: theme.textTheme.titleMedium),
          const SizedBox(height: ManoSpacing.md),
          ManoToggleRow(
            label: 'Actualizaciones de tus trabajos',
            value: prefs.jobUpdates,
            onChanged: notifier.setJobUpdates,
          ),
          gap,
          ManoToggleRow(
            label: 'Mensajes',
            value: prefs.messages,
            onChanged: notifier.setMessages,
          ),
          gap,
          ManoToggleRow(
            label: 'Promociones y novedades',
            value: prefs.promotions,
            onChanged: notifier.setPromotions,
          ),
          const SizedBox(height: ManoSpacing.lg),
          Text('Apariencia', style: theme.textTheme.titleMedium),
          const SizedBox(height: ManoSpacing.md),
          ManoToggleRow(
            label: 'Modo oscuro',
            value: ref.watch(darkModeProvider),
            onChanged: ref.read(darkModeProvider.notifier).set,
          ),
          const SizedBox(height: ManoSpacing.lg),
          const ManoOptionRow(
            icon: Icons.language,
            label: 'Idioma',
            detail: 'Español',
            onPressed: null,
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          const LegalRows(),
          const DeleteAccountRow(),
          const SizedBox(height: ManoSpacing.xl),
          Text(
            'Versión $requesterAppVersion',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.palette.faint,
            ),
          ),
        ],
      ),
    );
  }
}
