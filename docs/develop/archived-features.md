# Archived features

Mano launches without coins, projects and quotes. The code is deleted from the
apps, not hidden, and a full working copy is kept at the annotated git tag
**`archive/coins-projects`** (commit `5b31ad7`).

## What was removed

| Feature | In short |
|---|---|
| Mano coins | The balance, the history and the Recargar sheet (Nequi and PSE) in the provider's Billetera tab. |
| Paid leads | Browsing open projects, and buying a client's contact with coins. |
| Projects and quotes | The requester publishing a large project, comparing quotes and choosing one; the provider quoting. |
| Earnings | "Ganancias" in Billetera and Perfil. It was only ever a mock with invented figures: the gateway's `earningsSummary` is a stub. |

The provider app lost its Billetera tab with them. "Cuenta para pagos" is real
and stays in Perfil. The requester lost the centre "+" and its publish flow.

## Why

- **App Review Guideline 3.1.1.** Coins are digital credit spent inside the app
  to unlock something in it (a contact), so Apple expects them to be sold with
  in-app purchase, not Nequi or PSE. Google Play's payments policy is similar.
  Paying for a home service is different: it happens outside the app, so it may
  use other payment methods.
- **App Review Guideline 2.3.1.** An app may not carry hidden or undocumented
  features, so a switch that hides the code is not enough.
- Made-up earnings must not reach real professionals.

Mano charges a fee on booked jobs instead ([Paying for a job](job-payments.md)).
Coins may come back one day, in the way Thumbtack and Angi sell leads.

## How to restore

Look first, then take only the paths you need:

```bash
git fetch origin tag archive/coins-projects
git show --stat archive/coins-projects
git checkout archive/coins-projects -- <paths>
```

| Area | Paths |
|---|---|
| Domain | `packages/mano_domain/lib/src/{projects,wallet,earnings}`, `packages/mano_domain/test/{projects,wallet}` |
| Adapters | `packages/mano_data/lib/src/{projects,wallet,earnings}`, `packages/mano_data/test/{projects,wallet}`, `packages/mano_data/test/gateway/gateway_projects_test.dart` |
| State | `packages/mano_session/lib/src/{projects,wallet}`, `packages/mano_session/test/{projects,wallet}` |
| Widgets | `packages/mano_ui/lib/src/widgets/mano_{activity_tile,amount_pad,balance_hero,bar_chart,lead_card,pack_option,project_summary_card,quote_card}.dart` and their tests, `widgetbook/lib/src/wallet.dart` |
| Provider app | `apps/provider/lib/features/{projects,wallet}`, `apps/provider/lib/features/home/home_segments.dart`, `apps/provider/lib/features/profile/earnings_{section,breakdown_screen}.dart`, and the tests beside them |
| Requester app | `apps/requester/lib/features/projects`, `apps/requester/lib/shell/create_action_sheet.dart`, and the tests beside them |
| Docs | `docs/design/projects-and-quotes.md`, `docs/modules/{REQ-06-projects,PROV-07-projects,PROV-09-wallet}.md`, `docs/develop/billing.md` |

The folders are not enough on their own. These files were edited rather than
deleted, so compare them with the tag (`git diff archive/coins-projects -- <file>`)
and put the parts back by hand:

- the four package barrels (`mano_domain.dart`, `mano_data.dart`,
  `mano_session.dart`, `mano_ui.dart`);
- `marketplace_providers.dart` and `marketplace_refresh.dart` (`mano_session`);
- `activity_item.dart` and `activity_providers.dart` (projects in Actividad);
- `billing_documents.dart` and `billing_json.dart` (`mano_data`);
- both routers and navigation shells, and `ManoBottomNavBar`'s centre action.

`checkout_term.dart` and `billing_config.dart` moved from `wallet/` to
`payments/`, and `PsePersonType` now lives in `job_payment_draft.dart`: do not
restore second copies.

Before shipping coins again, settle the store rules above first.
