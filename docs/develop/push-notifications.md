# Push notifications

The apps use Firebase Messaging to get a device token. Android receives FCM
messages; iOS receives direct APNs, so the iOS token the backend stores is the
APNs device token, not an FCM token. See the iOS callback limitation below.

## What the app does

- `mano_data` wraps `firebase_messaging` in `FirebasePushNotifications`
  (the `PushNotifications` port from `mano_domain`).
- `mano_session` exposes `pushNotificationsProvider`, plus streams for
  foreground messages and notification taps.
- `PUSH_NOTIFICATIONS=true` in a config file enables Firebase initialization.
  Tests default to false, so they never touch a platform channel.
- The requester's registration sheet asks permission after "Sí, notifícame";
  the provider asks when onboarding finishes.
- On Android, a notification tap with a `deepLink` is routed through the
  app's existing router (`pushDeepLinksProvider`); only in-app paths such as
  `/jobs/1` are followed, never `//host` or full URLs.

## iOS direct APNs and FlutterFire

The backend sends iOS directly through APNs, not through FCM. FlutterFire only
delivers `onMessage`/`onMessageOpenedApp`/`getInitialMessage` callbacks for
messages sent by Firebase. On iOS this app still gets the APNs token, requests
permission and lets the OS display notifications, but those Dart callbacks do
not fire for direct APNs payloads, so `deepLink` taps are not routed on iOS
yet. To get them, either add a small native `UNUserNotificationCenter` bridge
or switch iOS backend delivery to FCM (which relays to APNs).

## Firebase files

Create/register these apps in the Firebase project:

| App | Android package | iOS bundle id |
|---|---|---|
| Requester | `com.manoInc.mano` | `com.manoInc.mano` |
| Provider | `com.manoInc.manoprofesional` | `com.manoapp.manoprofesional` |

Then place the generated files:

- `apps/requester/android/app/google-services.json`
- `apps/provider/android/app/google-services.json`
- `apps/requester/ios/Runner/GoogleService-Info.plist`
- `apps/provider/ios/Runner/GoogleService-Info.plist`

The Android files are only applied when present, so a checkout without them
still builds; it warns and push stays off. On iOS each plist is already in the
Runner target's resources; a new one must be added there too, not just to the folder.
These files identify the Firebase project; they are not the APNs `.p8` or the
FCM service-account JSON, which must stay out of the repo.

## iOS capability

Both `Runner.entitlements` carry `aps-environment`; exporting for App Store
Connect switches it to `production`. The App IDs need **Push Notifications**
enabled in the Apple Developer portal. `UIBackgroundModes` already contains
`remote-notification` for background messages.

The backend sends iOS directly through APNs, so the APNs auth key goes to the
backend secrets, not to Firebase. TestFlight and App Store builds use the
production APNs environment; only Xcode debug builds use sandbox.

## Android

The Google Services Gradle plugin is declared in each app's
`settings.gradle.kts` (version `4.6.0`) and applied when
`google-services.json` exists. Both manifests declare
`POST_NOTIFICATIONS` for Android 13+; `requestPermission()` asks for it at the
same point as on iOS.

## Backend registration

`deviceRegistrationProvider` (`mano_session`) keeps the device registered
through the `DeviceRegistry` port and the gateway's D12 mutations:

- **Signing in, starting the app signed in, or a new token:** `registerDevice`.
  The gateway upserts by token, so repeating it is safe. A failed call is not
  retried until the next of these.
- **Signing out or deleting the account:** `unregisterDevice`, from
  `SessionManager.beforeSignOut`, while the session is still valid. It waits at
  most 3 seconds and a failure never blocks the sign-out. A session that
  expires on its own cannot unregister; the next sign-in on the device takes
  the token over.

What `registerDevice` sends:

- `platform`: `ANDROID` or `IOS`
- `token`: FCM registration token on Android, APNs token on iOS
- `app`: `REQUESTER` or `PROVIDER`
- `apnsEnvironment`: `SANDBOX` or `PRODUCTION` on iOS, left out on Android

The environment is derived from the build: debug is sandbox, profile/release
is production. Do not send the FCM token for iOS, and do not reuse an APNs
sandbox token in production.

`firebase_messaging` 17 marks `getToken`/`onTokenRefresh` as deprecated in
favor of Firebase Installation IDs (FID, `register()`/`onRegistered`). The app
still uses FCM tokens because the current gateway contract targets `token`;
migrating both sides to `fid` is a separate change.

## Try it

1. Run on a physical device with the Firebase files in place.
2. Let the permission prompt appear; for the requester it is the onboarding
   sheet, for the provider it is the end of onboarding.
3. Send a test message from the Firebase console to the Android FCM token, or
   through the backend to the iOS APNs token.
4. On Android, tap the notification and confirm its `deepLink` opens the
   right screen. On iOS, the system banner opens the app; deep-link routing
   waits on the native bridge or FCM relay described above.
