# Provider journey (Mano Profesionales)

```mermaid
flowchart LR
    A[Sign up] --> B[Profile + documents]
    B --> C[Pending verification]
    C -- approved --> D[Publish offers]
    D --> E[Set availability]
    E --> F[Incoming requests]
    F -- accept --> G[Agenda]
    G --> H[Start] --> I[Finish<br/>log hours if hourly]
```

## Screens

| Tab | Screens | What happens |
|---|---|---|
| **Inicio** | Requests (Pendientes / Respondidas) | Read a request and its message; accept it (it lands on the agenda) or reject it with an optional reason. |
| **Agenda** | Calendar → Job; Availability | Start a job, finish it (hourly jobs log hours in half-hour steps), or cancel. Set weekly hours, block dates, share a calendar link. |
| **Bandeja** | Inbox → Chat | Talk to clients. |
| **Perfil** | Profile; My services → Offer editor; Cuenta para pagos | Publish, edit, pause, reactivate or delete offers. Edit the profile and register where payouts go. |

## Verification

New professionals start **pending verification**. They can complete their
profile, but cannot publish services or receive requests until Mano's staff
approve their documents. Staff can approve, reject (with a reason) or ask for
more information.

!!! note "Today"
    The verification gate isn't enforced yet: there is no auth backend. See
    `POLISH.md`.
