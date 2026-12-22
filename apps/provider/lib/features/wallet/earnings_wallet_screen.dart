import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mano_ui/mano_ui.dart';

import '../profile/earnings_section.dart';

/// Billetera without coins: what the provider earned and where it is paid.
class EarningsWalletScreen extends ConsumerWidget {
  const EarningsWalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ManoSpacing.md,
            ManoSpacing.md,
            ManoSpacing.md,
            ManoSpacing.lg,
          ),
          children: [
            Text('Billetera', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: ManoSpacing.md),
            const EarningsSection(),
            const SizedBox(height: ManoSpacing.lg),
            ManoOutlineButton(
              label: 'Cuenta para pagos',
              onPressed: () => context.push('/profile/payout'),
            ),
          ],
        ),
      ),
    );
  }
}
