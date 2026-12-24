# Billing: payouts

The provider app registers where Mano sends its payouts, on the gateway's D6
fields served by mano-billing over gRPC (`mano-gateway/docs/billing.md`).
Offline mode and tests use the in-memory mocks. What a requester pays is
[Paying for a job](job-payments.md). Coins and paid leads were removed: see
[Archived features](archived-features.md).

## What is live and what is not

| Feature | Gateway fields | Status | Mobile |
|---|---|---|---|
| Payout banks | `payoutBanks { code name }` | **live** | `payoutBanksProvider` |
| Payout account | `registerPayoutAccount(input)` | **live**, write only | `GatewayPayoutAccounts` |
| Job payments | `payJob`, `jobPayment`, `checkoutTerms`, `pseBanks` | **live** | [Paying for a job](job-payments.md) |
| Saved payment methods | `myPaymentMethods` and friends | **stub** (no vault in billing) | `MockPaymentMethods` |
| Earnings | `earningsSummary` | **stub** | none: the apps show no earnings until it serves real figures |
| `myPayouts`, `requestPayout` | | live on the gateway | not used yet |

The platform fee is 5% of a job payment (`PLATFORM_FEE_BPS=500`), netted out of
the provider's payout.

## Payout account

The screen is Perfil → "Cuenta para pagos" ([PROV-08](../modules/PROV-08-account.md)).

- `payoutBanks` feeds "¿En qué banco?". The app has no static bank list: the
  offline mock serves `mockBanks` (`mano_data/lib/src/mock/mock_banks.dart`).
- `registerPayoutAccount(input)` sends exactly one of `wallet { phone }` or
  `bank { bankCode, accountType, accountNumber }`, plus `holder { name,
  email, legalIdType, legalId }`. The holder email is prefilled from the
  session ("Correo del titular").
- The gateway has **no read** of the payout account and **no remove**.
  `GatewayPayoutAccounts.current()` returns the account registered in this
  session only, so Perfil shows none after a restart, and "Eliminar cuenta"
  answers "No pudimos completar esta acción." Registering again replaces the
  account on billing's side.

## Errors

Billing errors reach the app as `"{TonicCode}: message"`, which `guardGateway`
maps: `NotFound` to `DataNotFound`, `Unavailable` to `DataUnavailable`, and
everything else (for example `FailedPrecondition: the payer must accept the
checkout terms`) to `DataRejected`. Screens never show the backend's wording.

## Opening the bank page

`externalLinkOpenerProvider` (`mano_session/lib/src/links/`) wraps
`url_launcher`'s `launchUrl(uri, mode: LaunchMode.externalApplication)`.
The app never calls `canLaunchUrl`, so no Android `<queries>` or iOS
`LSApplicationQueriesSchemes` entries are needed. Tests replace the provider
with a recorder.

## Trying it locally

Run mano-billing in memory with its fake payment provider and point the
gateway at it (`mano-gateway/docs/local-stack.md`):

```bash
(cd ../mano-billing && PLATFORM_FEE_BPS=500 BIND_ADDR=127.0.0.1:50057 \
  METRICS_ADDR=127.0.0.1:9097 ./target/debug/manobilling)
# gateway: the usual env plus BILLING_URL=http://127.0.0.1:50057
```

## Tests

- `mano_domain/test/payouts/payout_account_draft_test.dart`.
- `mano_data/test/payouts/gateway_payout_accounts_test.dart` (`MockClient`), and
  the mock tests.
- `apps/provider/test/features/payouts/payout_screen_test.dart`: billing's
  banks and a refused removal.
- `apps/provider/integration_test/account_flow_test.dart` on the A36.
