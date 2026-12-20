# Continuous delivery

```
merge to main ──▶ deploy.yml: tests ──▶ testers (Play closed track + TestFlight)
                                             │
            Actions → Promote (one click) ──▶ production + store listing
```

## Every merge: testers

Every push to `main` (except docs-only changes) runs `.github/workflows/deploy.yml`:

1. **ci**: the same `flutter.yml` that gates PRs, which runs `dart analyze`, every test suite and
   `fastlane lanes`. If anything fails, nothing ships.
2. **android**: builds signed AABs and uploads them to the Play testing track
   (`PLAY_TRACK` repo variable, default `alpha`, which is Closed testing).
3. **ios**: archives, signs and uploads both apps to TestFlight. The last commit message
   becomes "What to test".

Run it by hand: Actions → Deploy → *Run workflow*, or `gh workflow run deploy.yml -f platform=ios`.

## Production: Promote

Actions → Promote → choose `all`, `android` or `ios`, and a Play rollout (`1` = everyone,
`0.2` = 20%). Or from the CLI: `gh workflow run promote.yml -f platform=android -f rollout=0.2`.

- **Play**: promotes the release already on the testing track to production, and uploads the
  store listing and screenshots. Google reviews it, usually within hours.
- **App Store**: submits the latest TestFlight build of the pubspec version name for review,
  with the listing and screenshots. It is released automatically once Apple approves it.

The binary is never rebuilt, so production gets exactly what testers had.

**Hotfix:** merge the fix, wait about 25 minutes for testers to get it, smoke-test it, then
Promote. For urgent iOS fixes, request an expedited review in App Store Connect.

Bump the version name (`pubspec.yaml` and `lib/config.dart`) before promoting a new iOS
release: App Store versions cannot be reused once they are live.

## Store listings

Listings live in `fastlane/metadata/<app>/`, one folder per app, and ship with Promote. Language folders follow each store (for example):

    fastlane/metadata/requester/android/es-419/{title,short_description,full_description}.txt
    fastlane/metadata/requester/android/es-419/images/phoneScreenshots/*.png
    fastlane/metadata/requester/ios/metadata/es-MX/{name,subtitle,description,keywords}.txt
    fastlane/metadata/requester/ios/screenshots/es-MX/*.png

A store whose folder is missing or empty is skipped, so a missing listing never blanks the
live one. To start from what is live now, download it once:

```bash
bundle exec fastlane supply init --package_name com.manoInc.mano \
  --metadata_path fastlane/metadata/requester/android
bundle exec fastlane deliver download_metadata --app_identifier com.manoInc.mano \
  --metadata_path fastlane/metadata/requester/ios/metadata
```

## Build numbers

CI sets the build number to `git rev-list --count HEAD`. It grows with every commit on
`main`, needs no stored state, and is the same on both stores. The version name still comes
from `pubspec.yaml` (see [Android release](release-android.md)). Re-running the same commit
reuses its number, which the stores reject, so push a new commit instead.

## Credentials

| Store | How CI signs in | Where it is configured |
|---|---|---|
| Play | Keyless: GitHub's OIDC token is exchanged for the `mano-play-publisher` service account (Workload Identity provider `github-mobile`, only `manoinc/mano-mobile` on `main`) | Repo variables `GCP_WIF_PROVIDER`, `GCP_PLAY_SERVICE_ACCOUNT`; Play Console → Users and permissions |
| Android signing | The upload keystore is written to `key.properties` at build time | Secrets `ANDROID_{REQUESTER,PROVIDER}_KEYSTORE_B64`, `…_STORE_PASSWORD`, `…_KEY_PASSWORD` |
| App Store | An App Store Connect API key (Admin) for Xcode cloud signing and Fastlane | Secrets `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` |

`KEYSTORE_B64` is `base64 -w0 mano-requester-upload.jks`. `ASC_KEY_P8` is the `.p8` file's
text. In Play Console the service account needs *Release to testing tracks*, *Release to
production* and *Manage store presence* on both apps.
