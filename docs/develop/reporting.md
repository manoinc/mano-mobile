# Reporting people and content

Apple (1.2) and Google Play ask apps with user content for a way to report it.
"Reportar" (a flag) opens one sheet and files a **queja** with Mano's staff.

| Where | App | What is reported |
|---|---|---|
| The chat's app bar | both | the conversation and the other person |
| The professional's profile, app bar | requester | the profile |
| Each review | requester: a professional's reviews; provider: the ones received | the review, its author and its text |

A guest is asked for an account first. The person picks a reason (Acoso o
insultos, Contenido inapropiado, Posible estafa, Otro motivo) and may add a
comment. Once sent, the ticket also shows among their support requests.

| Layer | What |
|---|---|
| `mano_ui` | `ManoReportSheet` |
| `mano_session/src/support/content_report.dart` | `ReportTarget` builds the `SupportTicketDraft`; `reportContentProvider` files it |
| gateway | `createSupportTicket(kind: QUEJA)`; the ids are in the description, since a ticket has no field for them |

## Backend gaps

- **Block.** The gateway has no mutation to block a person, so the apps offer
  no "Bloquear". Apple 1.2 asks for it too; it needs a block list that
  chatservice enforces.
- **Reported content.** A ticket has no reference to what it reports, and
  nothing hides a reported review or message until staff act on it.
