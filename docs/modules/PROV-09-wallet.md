# PROV-09 Billetera & Recargar (provider)

> **Behind `MANO_PROJECTS`.** Mano no longer sells large projects or the
> coins that paid for their leads, so a build shows the coin wallet only when
> it is compiled with `--dart-define=MANO_PROJECTS=true`. Off, which is the
> default, Billetera is the earnings page described in
> [Billetera without coins](#billetera-without-coins), and nothing here
> (balance, history, Recargar) is called. See
> [the projects switch](../develop/billing.md#the-projects-switch).

Providers pay for project leads with Mano coins; accepting a service request
is free. With the switch on, Billetera shows the balance and its
history; Recargar buys a pack by Nequi or PSE. Live on billing (D6), see
[Billing](../develop/billing.md).

## Prices

Billing serves the real values; the offline mock mirrors them. Details in
[Billing](../develop/billing.md#prices).

| Pack | Coins | Bonus | Price |
|---|---|---|---|
| `pack-20` | 20 | 0 | $20.000 |
| `pack-50` | 50 | 5 | $50.000 |
| `pack-100` | 100 | 20 | $100.000 |

| Lead category | Coins |
|---|---|
| Cleaning | 4 |
| Gardening | 4 |
| Plumbing | 5 |
| Electrical | 5 |
| Painting | 6 |
| Any other (default) | 5 |

The platform fee is 5% of a job payment (`PLATFORM_FEE_BPS=500`), netted out of the provider's payout.

## Screens and routes

| Route | Class | File | Entry |
|---|---|---|---|
| `/wallet` (switch on) | `WalletScreen` | `features/wallet/wallet_screen.dart` | Billetera tab |
| `/wallet` (switch off) | `EarningsWalletScreen` | `features/wallet/earnings_wallet_screen.dart` | Billetera tab |
| sheet | `showRechargeSheet` | `features/wallet/recharge_sheet.dart` | "Recargar" on Billetera, or the insufficient-coins sheet on Inicio |

## Billetera without coins

The default build. `EarningsWalletScreen` is a list with these parts, top to
bottom:

| Part | Text | What it is |
|---|---|---|
| Title | "Billetera" | Plain headline |
| `EarningsSection` | "Ganancias" | The same widget Perfil shows: period tabs, the total, bars and "Ver desglose" |
| Payout account | "Cuenta para pagos" | `ManoOutlineButton` that pushes `/profile/payout` |

`EarningsSection` has three states, in Perfil and in Billetera alike: a
skeleton (`ManoSkeletonList`) under "Ganancias" while it loads; the figures;
and, on a failed read, "No pudimos cargar tus ganancias." with "Reintentar",
which invalidates the period's read. The screen never calls the coin wallet.

The figures come from `MockEarningsRepository`, even against the live
gateway, because the gateway's `earningsSummary` is a stub (see
[Billing](../develop/billing.md#what-is-live-and-what-is-not)). They are
simulated until the backend serves real earnings.

## Billetera (coins, switch on)

`ManoBalanceHero` with the live balance, "Recargar" (the one flame action) and
"Cómo funciona". While a purchase is waiting or timed out, a `ManoNotice` says
"Tienes una recarga en proceso". Activity is grouped as Esta semana, Este mes
and Antes.

## Recargar

Researched on Mobbin. Airbnb's "Confirm and pay" and Thumbtack's payment
details give the single checkout: terms right above one pay button. Cash App
does its top-up in a sheet. Wise and Nu give the status screens: a plain
headline, what happens next, and a live waiting line.

1. **Form** (`PurchaseForm`): billing's packs (`ManoPackOption`, the middle
   one preselected), "Cómo quieres pagar" (Nequi / PSE chips), then:
   - Nequi: "Celular de Nequi".
   - PSE (`PseFields`): "Elige tu banco" opens `showBankPicker` over
     `pseBanks`, then Persona natural / jurídica, the document type and
     "Número de documento".
   - "Correo para el recibo", only when the session has no email.
   - `ManoToggleRow` "Acepto los términos de pago", with the terms as links.
   - "Pagar · $50.000", disabled until the draft is valid.
2. **Status** (`PurchaseStatusView` over `ManoPaymentStatus`):
   - "Aprueba el pago en Nequi" / "Esperando a Nequi…".
   - "Termina el pago en tu banco" with "Ir a mi banco" (system browser).
   - "Estamos preparando tu pago" while the PSE link is not ready.
   - "¡Listo! +55 coins" / "Ya tienes 80 Mano coins." with "Listo".
   - "Tu pago sigue en proceso" with "Revisar de nuevo".
   - "No pudimos hacer la recarga" / "El pago fue rechazado. No te cobramos
     nada." with "Intentar de nuevo", which goes back to the filled form.

Every status but the success also offers "Cerrar". Closing does not cancel the
wait.

## Domain and state

| Layer | What |
|---|---|
| `mano_domain/src/wallet/` | `CoinPurchaseDraft` (+ `CoinPurchaseProblem`), `CoinPurchase` (`AwaitingApproval`, `BankRedirect`, `PurchasePending`, `PurchaseCompleted`), `CheckoutTerm`, `WalletRepository` |
| `mano_domain/src/shared/` | `Bank`, `LegalIdType` + `isValidLegalId` (shared with payouts) |
| `mano_data` | `GatewayWalletRepository`, `billing/billing_documents.dart`, `billing/billing_json.dart`, `MockWalletRepository` |
| `mano_session/src/wallet/` | `walletRepositoryProvider`, `coinPacksProvider`, `checkoutTermsProvider`, `pseBanksProvider`, `CoinPurchaseController` / `coinPurchaseProvider`, `BillingConfig` |
| `mano_session/src/links/` | `externalLinkOpenerProvider` (url_launcher) |
| `mano_ui` | `ManoPaymentStatus` (new), `ManoPackOption`, `ManoToggleRow` |

## Tests

- `apps/provider/test/features/wallet/recharge_sheet_test.dart`,
  `wallet_screen_test.dart`, with `test/support/fake_billing.dart`
  (`ScriptedWallet`, `FakeLinks`, `billingOverrides`).
- `apps/provider/test/features/wallet/earnings_wallet_screen_test.dart`: the
  switch-off Billetera.
- `apps/provider/integration_test/wallet_flow_test.dart`: Nequi until the
  coins land (offline mock), PSE until the bank page opens.
