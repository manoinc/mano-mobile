# Navigation

Both apps use `go_router` with a `StatefulShellRoute`: four tabs keep their own
history, and the centre **+** is an action, not a tab. Who reaches the router at
all (signed in, guest or onboarding) is decided *before* it mounts, by each
app's root. The redirects that exist are the ones the projects switch needs and
the provider's old-link mappings, both below.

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
+  → CreateActionSheet (a sheet, not a route)
```

Root: `ManoRoot` (`lib/root.dart`) shows the tour, sign-in, registration, or the
shell for signed-in users and guests.

The centre **+** is drawn only with `MANO_PROJECTS` on. With it off (the
default) the bar has four tabs and no centre button; the routes `/publish` and
`/projects/project/:id` still exist but redirect, `/publish` to `/home` and
`/projects/project/:id` to `/projects` (`projectsRedirect`).

## Provider (`apps/provider/lib/shell/provider_router.dart`)

```
/home                              ProviderHomeScreen    PROV-04 (requests live here)
/agenda                            AgendaScreen          PROV-05
  /agenda/job/:id                  AgendaJobScreen       PROV-05
/inbox                             ProviderInboxScreen   PROV-06
  /inbox/:conversationId  [root]   ChatScreen            PROV-06
/services                          MyServicesScreen      PROV-02
  /services/availability           AvailabilityScreen    PROV-03
  /services/new           [root]   OfferEditorScreen     PROV-02
  /services/offer/:id     [root]   OfferEditorScreen     PROV-02
/profile                           ProviderProfileScreen
  /profile/edit           [root]   EditProfileScreen     PROV-08
  /profile/support        [root]   SupportScreen         PROV-08
  /profile/payout         [root]   PayoutScreen          PROV-08
+  → /services/new
```

Root: `lib/main.dart` shows `ProfessionalOnboardingScreen` when signed out
(PROV-01), then the shell.

`/wallet` (the Billetera tab) builds `EarningsWalletScreen` with
`MANO_PROJECTS` off and the coin `WalletScreen` with it on. With it off,
`/home/project/:id` redirects to `/home` (`legacyRedirect`), which also maps
the old `/requests` and `/services…` paths.

`[root]` routes open on the root navigator and cover the bottom bar (booking,
chat, the offer editor).

## Navigating

```dart
context.push('/home/service/$id');   // deeper, keeps back
context.go('/agenda');               // switch tab
```

Routes are registered once, centrally. A module replaces its screen classes but
never edits the router.
