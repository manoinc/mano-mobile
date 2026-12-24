# Store listings

What people read on Google Play and the App Store is code: text files in
`fastlane/metadata/<app>/`, reviewed in a PR and uploaded by
[Promote](deployment.md#production-promote). Edits made by hand in the consoles
are overwritten by the next Promote.

Play uses `es-419` and the App Store `es-MX`, its Latin American Spanish: it has
no `es-CO`.

## Edit a text

1. Change the file for the store. The description and release notes exist once
   per store, so change both.
2. Run `ruby tools/check_listings.rb`. CI runs it too, and fails on a missing,
   empty or too long file.
3. Open a PR, merge it, then run Promote.

**Play**, in `<app>/android/es-419/`:

| File | Limit |
|---|---|
| `title.txt` | 30 |
| `short_description.txt` | 80 |
| `full_description.txt` | 4000 |
| `changelogs/default.txt` (release notes) | 500 |

**App Store**, in `<app>/ios/metadata/es-MX/`:

| File | Limit |
|---|---|
| `name.txt`, `subtitle.txt` | 30 each |
| `promotional_text.txt` | 170 |
| `description.txt`, `release_notes.txt` | 4000 each |
| `keywords.txt` | 100 bytes (an accent counts twice); commas, no spaces |
| `support_url.txt`, `marketing_url.txt`, `privacy_url.txt` | https URLs |

Update both release notes before every Promote. The App Store takes none for an
app's first version, so fastlane skips them that once.

Follow [Voice and copy](../brand/voice.md), and only describe what the released
app does: both stores reject a listing that promises more.

## Add screenshots

Promote skips images until the first one is committed, separately for each app
and store. Put them here, named in the order they should appear
(`01_inicio.png`, `02_ofertas.png`):

    fastlane/metadata/<app>/android/es-419/images/phoneScreenshots/*.png
    fastlane/metadata/<app>/android/es-419/images/featureGraphic.png
    fastlane/metadata/<app>/android/es-419/images/icon.png
    fastlane/metadata/<app>/ios/screenshots/es-MX/*.png

| Image | Size |
|---|---|
| Play phone screenshots | 2 to 8; each side 320 to 3840 px, the long side at most twice the short one |
| Play feature graphic | 1024 × 500 |
| Play icon | 512 × 512 |
| App Store screenshots | 1 to 10, iPhone 6.9": 1320 × 2868 (or 1290 × 2796), no transparency |

Once there are images, the folder is the truth: Promote replaces what the store
has. Until then, upload them by hand in each console, because neither store
publishes an app without screenshots.

## App Review sign-in

Reviewers cannot receive a Colombian SMS, so they sign in with a test phone that
has a fixed code. `ios/metadata/review_information/notes.txt` explains it with two
placeholders, `{{REVIEW_PHONE}}` and `{{REVIEW_CODE}}`. **Never replace them with real
values in the repo**: Promote fills them in from these GitHub secrets, and stops
before contacting the App Store if one is missing.

| Secret | Value |
|---|---|
| `REVIEW_REQUESTER_PHONE`, `REVIEW_PROVIDER_PHONE` | 10 digits, without `+57` |
| `REVIEW_REQUESTER_CODE`, `REVIEW_PROVIDER_CODE` | 6 digits |

```bash
gh secret set REVIEW_REQUESTER_PHONE   # asks for the value
```

Use a different phone per app, because an account keeps the role it was created
with. Before promoting:

- mano-auth must accept the fixed code for these numbers in production.
- The provider account must already be verified, as the notes tell the reviewer.
- Sign in with both on a TestFlight build.

## Set once by hand

Fastlane does not send these, so fill them in before the first Promote:

- **Play Console**: privacy policy (`https://manoapp.co/privacidad`), website and
  support email, category, content rating, data safety, and *App access* with
  the same test phone and code. The default language must be `es-419`.
- **App Store Connect**: App Review contact (name, phone, email), copyright,
  category, age rating and App Privacy. The primary language should be `es-MX`;
  any other language there needs its own texts.
