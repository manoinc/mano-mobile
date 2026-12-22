import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_provider/features/profile/earnings_section.dart';
import 'package:mano_provider/shell/provider_router.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../../support/fake_session_repository.dart';
import '../../support/pump_app.dart';

/// Earnings as a test scripts them: a summary, a failure, or no answer yet.
final class _ScriptedEarnings implements EarningsRepository {
  _ScriptedEarnings(this.buckets);

  final List<int> buckets;
  bool failing = false;
  Completer<EarningsSummary>? hold;

  @override
  Future<EarningsSummary> summary(EarningsPeriod period) {
    if (hold != null) return hold!.future;
    if (failing) return Future.error(StateError('down'));
    return Future.value(_summary(period));
  }

  EarningsSummary _summary(EarningsPeriod period) => EarningsSummary(
    period: period,
    buckets: [
      for (var i = 0; i < buckets.length; i++)
        EarningsBucket(start: DateTime(2026, 12, 1 + i), amountCop: buckets[i]),
    ],
    recent: const [],
  );
}

Future<dynamic> _pump(WidgetTester tester, EarningsRepository earnings) =>
    pumpRouterAt(
      tester,
      '/wallet',
      session: FakeSessionRepository(onRestore: () async => Ok(fakeSession())),
      overrides: [earningsRepositoryProvider.overrideWithValue(earnings)],
    );

void main() {
  testWidgets('shows the title, Ganancias and the week total', (tester) async {
    await _pump(tester, _ScriptedEarnings([300000, 465000]));
    expect(find.text('Billetera'), findsWidgets);
    expect(find.text('Ganancias'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('earnings-total'))).data,
      ManoFormat.cop(765000),
    );
    expect(find.text('Recargar'), findsNothing);
  });

  testWidgets('Ver desglose opens the breakdown', (tester) async {
    final c = await _pump(tester, _ScriptedEarnings([765000]));
    await tester.tap(find.text('Ver desglose'));
    await tester.pumpAndSettle();
    expect(routerPath(c), '/profile/earnings');
    expect(c.read(providerRouterProvider).state.uri.queryParameters, {
      'period': 'week',
    });
  });

  testWidgets('Cuenta para pagos opens the payout account', (tester) async {
    final c = await _pump(tester, _ScriptedEarnings([765000]));
    await tester.tap(find.text('Cuenta para pagos'));
    await tester.pumpAndSettle();
    expect(routerPath(c), '/profile/payout');
  });

  testWidgets('no jobs shows zero and the chart', (tester) async {
    await _pump(tester, _ScriptedEarnings([0, 0, 0, 0]));
    expect(
      tester.widget<Text>(find.byKey(const Key('earnings-total'))).data,
      ManoFormat.cop(0),
    );
    expect(find.byType(ManoBarChart), findsOneWidget);
  });

  testWidgets('a failing repository offers Reintentar', (tester) async {
    final earnings = _ScriptedEarnings([765000])..failing = true;
    await _pump(tester, earnings);
    expect(find.text('No pudimos cargar tus ganancias.'), findsOneWidget);
    expect(find.byKey(const Key('earnings-total')), findsNothing);
    earnings.failing = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('earnings-total')), findsOneWidget);
    expect(find.text('No pudimos cargar tus ganancias.'), findsNothing);
  });

  testWidgets('Reintentar shows the skeleton until the answer arrives', (
    tester,
  ) async {
    final earnings = _ScriptedEarnings([765000])..failing = true;
    await _pump(tester, earnings);
    expect(find.text('No pudimos cargar tus ganancias.'), findsOneWidget);
    earnings
      ..failing = false
      ..hold = Completer();

    await tester.tap(find.text('Reintentar'));
    await tester.pump();

    expect(find.byType(ManoSkeletonList), findsOneWidget);
    expect(find.text('No pudimos cargar tus ganancias.'), findsNothing);

    earnings.hold!.complete(earnings._summary(EarningsPeriod.week));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('earnings-total')), findsOneWidget);
  });

  testWidgets('while loading it shows a skeleton and no total', (tester) async {
    final earnings = _ScriptedEarnings([1])..hold = Completer();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [earningsRepositoryProvider.overrideWithValue(earnings)],
        child: MaterialApp(
          theme: ManoTheme.light(),
          home: const Scaffold(
            body: SingleChildScrollView(child: EarningsSection()),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ManoSkeletonList), findsOneWidget);
    expect(find.text('Ganancias'), findsOneWidget);
    expect(find.byKey(const Key('earnings-total')), findsNothing);
  });

  testWidgets('never reads the coin wallet', (tester) async {
    final wallet = _CountingWallet();
    await pumpRouterAt(
      tester,
      '/wallet',
      session: FakeSessionRepository(onRestore: () async => Ok(fakeSession())),
      overrides: [walletRepositoryProvider.overrideWithValue(wallet)],
    );
    expect(find.text('Ganancias'), findsOneWidget);
    expect(wallet.calls, 0);
  });
}

/// A wallet that counts every read, to prove the coin wallet stays unused.
final class _CountingWallet implements WalletRepository {
  int calls = 0;

  @override
  Future<Wallet> wallet() async {
    calls++;
    return const Wallet(balance: 0);
  }

  @override
  Future<List<CoinTransaction>> history() async {
    calls++;
    return const [];
  }

  @override
  Future<List<CoinPack>> packs() async {
    calls++;
    return const [];
  }

  @override
  Future<LeadPricing> leadPrices() async {
    calls++;
    return LeadPricing.launch;
  }

  @override
  Future<Result<CoinPurchase, DataFailure>> buyPack(CoinPurchaseDraft draft) {
    calls++;
    throw UnimplementedError();
  }

  @override
  Future<Result<List<CheckoutTerm>, DataFailure>> checkoutTerms() {
    calls++;
    throw UnimplementedError();
  }

  @override
  Future<Result<List<Bank>, DataFailure>> pseBanks() {
    calls++;
    throw UnimplementedError();
  }
}
