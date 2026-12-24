# Navigation

Both apps use `go_router` with a `StatefulShellRoute`: four tabs keep their own
history. Who reaches the router at
all (signed in, guest or onboarding) is decided *before* it mounts, by each
app's root. Each router's only redirect is `legacyRedirect`, which sends the
links of removed or moved screens to a live tab.

## Requester (`apps/requester/lib/shell/app_router.dart`)

```
/home                              HomeTabScreen
  /home/search?category=           SearchScreen          REQ-01
  /home/service/:id                ServiceDetailScreen   REQ-01
  /home/service/:id/offers         OffersScreen          REQ-02
  /home/book/:offerId     [root]   BookingScreen         REQ-03
/projects   ("Actividad")          ProjectsTabScreen     REQ-04
  /projects/job/:id                JobDetailScreen       REQ-04
/inbox                             InboxTabScreen        REQ-05
  /inbox/:conversationId  [root]   ChatScreen            REQ-05
/provider/:providerId    [root]    ProviderProfileScreen REQ-07
  /provider/:providerId/reviews    ProviderReviewsScreen REQ-07
  /home/addresses                  AddressesScreen       REQ-08
/profile                           ProfileTabScreen      REQ-08
  /profile/personal                PersonalInfoScreen    REQ-08
  /profile/addresses               AddressesScreen       REQ-08
  /profile/payments                PaymentMethodsScreen  REQ-08
  /profile/history                 OrderHistoryScreen    REQ-08
  /profile/history/job/:id         JobDetailScreen       REQ-08
  /profile/support                 SupportScreen         REQ-08
  /profile/settings                SettingsScreen        REQ-08
```

Root: `ManoRoot` (`lib/root.dart`) shows the tour, sign-in, registration, or the
shell for signed-in users and guests.

`/projects` is the path of the Actividad tab, kept because push notifications
link to it. `legacyRedirect` maps:

| Old link | Goes to |
|---|---|
| `/publish` | `/home` |
| `/projects/project/:id` | `/projects` |

## Provider (`apps/provider/lib/shell/provider_router.dart`)

```
/home                              ProviderHomeScreen    PROV-04 (requests live here)
/agenda?tab=availability           AgendaScreen          PROV-05, PROV-03
  /agenda/job/:id                  AgendaJobScreen       PROV-05
/inbox                             ProviderInboxScreen   PROV-06
  /inbox/:conversationId  [root]   ChatScreen            PROV-06
/profile                           ProviderProfileScreen
  /profile/reviews                 ReviewsScreen         REVIEWS-01
  /profile/edit           [root]   EditProfileScreen     PROV-08
  /profile/support        [root]   SupportScreen         PROV-08
    /profile/support/:id  [root]   SupportThreadScreen   PROV-08
  /profile/identity       [root]   IdentityScreen
  /profile/payout         [root]   PayoutScreen          PROV-08
  /profile/services                MyServicesScreen      PROV-02
    /profile/services/new       [root]  OfferEditorScreen  PROV-02
    /profile/services/offer/:id [root]  OfferEditorScreen  PROV-02
```

Root: `lib/main.dart` shows `ProfessionalOnboardingScreen` when signed out
(PROV-01), then the shell.

`legacyRedirect` maps:

| Old link | Goes to |
|---|---|
| `/requests`, `/home/project/:id` | `/home` |
| `/wallet`, `/profile/earnings` | `/profile` |
| `/agenda/availability`, `/services/availability` | `/agenda?tab=availability` |
| any other `/services…` | `/profile/services…` |

`[root]` routes open on the root navigator and cover the bottom bar (booking,
chat, the offer editor).

## Navigating

```dart
context.push('/home/service/$id');   // deeper, keeps back
context.go('/agenda');               // switch tab
```

Routes are registered once, centrally. A module replaces its screen classes but
never edits the router.
