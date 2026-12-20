# Continuous delivery

Every push to `main` (except docs-only changes) runs `.github/workflows/deploy.yml`:

1. **ci** — the same `flutter.yml` that gates PRs: `dart analyze` and every test suite.
   If anything fails, nothing ships.
2. **android** — signed AABs for both apps, uploaded to the Play **closed testing**
   track (`PLAY_TRACK` repo variable, default `alpha`).
3. **ios** — archives both apps and uploads them to App Store Connect, where they
   appear in **TestFlight**.

Nothing is ever sent to the Play production track or submitted for App Store review;
promoting a build is done by hand in each console.

## Manual runs

Actions → Deploy → *Run workflow* on `main`, choosing `all`, `android` or `ios`.
From the CLI: `gh workflow run deploy.yml -f platform=ios`.

## Build numbers

CI sets the build number to `git rev-list --count HEAD`. It grows with every commit
on `main`, needs no stored state, and is the same on both stores. The version name
still comes from `pubspec.yaml` (see [Android release](release-android.md)).
Re-running the same commit reuses its number, which the stores reject; push a new
commit instead.

## Signing

| Platform | How | Secrets |
|---|---|---|
| Android | The upload keystore is written to `key.properties` at build time | `ANDROID_{REQUESTER,PROVIDER}_KEYSTORE_B64`, `…_STORE_PASSWORD`, `…_KEY_PASSWORD`, `PLAY_SERVICE_ACCOUNT_JSON` |
| iOS | Xcode cloud signing with an App Store Connect API key (Admin) fetches certificates and profiles | `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` |

`KEYSTORE_B64` is `base64 -w0 mano-requester-upload.jks`. `ASC_KEY_P8` is the
`.p8` file's text. The service account needs *Release to testing tracks* on both apps.
