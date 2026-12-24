# Separating Highest Dhamma from WeBuddhist

What this app shares with WeBuddhist on purpose, what it needs of its own, and
what in the code still points at WeBuddhist. Never write key values here.

## App environment (`.env.dev`, `.env.staging`, `.env.prod`)

| Variable | Needed | Use WeBuddhist's? |
| --- | --- | --- |
| `BASE_API_URL` | yes | Yes: same backend |
| `LIBRARY_API_URL` | yes | Yes: same library |
| `LIBRARY_API_KEY` | yes | Yes for testing. The testing library answers 401 if this key is sent with `X-Application: highest-dhamma`, so the app sends no such header to the library. Get this app its own before release, so it can be limited or replaced without touching WeBuddhist |
| `LIBRARY_CHANTS_TAG_ID` | yes | Yes: it names a tag in the shared library |
| `ENVIRONMENT` | yes | Same values: `development`, `staging`, `production` |
| `POSTHOG_API_KEY` | no | No: its own project, or leave empty (analytics off) |
| `CLARITY_PROJECT_ID` | no | No: its own project, or leave empty (recordings off) |
| `LOCATIONIQ_TOKEN` | no | Can be shared; empty hides venue search |
| `STT_API_URL` | no | Not needed while prayer requests are off |
| `LEARN_TAB_ENABLED`, `REELS_API_BASE_URL` | no | Not needed while Learn is off |
| `AUTH0_*` | no | The app signs in with Firebase and no longer reads these |

Everything in these files ships inside the app and can be read from it.

## Before the app works with the backend

1. **Register the app ID.** Every request carries `X-Application: highest-dhamma`,
   and the backend answers 400 until a WeBuddhist super admin registers that ID,
   on each server (testing, then production).
2. **Link the foundation's space** to the app ID. Only linked spaces show.
3. **Add this app to WeBuddhist's Firebase project** (`webuddhist-app`). It has to
   be that project, because the backend accepts sign-ins from one project only.
   Add an Android app for `com.webuddhist.highestdhamma` with its signing
   fingerprints, and an iOS app for the same ID, then replace the
   `google-services.json` and `GoogleService-Info.plist` files.

## Secrets for a release pipeline

Android has one: [ANDROID_RELEASES.md](ANDROID_RELEASES.md). iPhone has none yet:
this repo's copies of WeBuddhist's workflows run only in its repo. The full set:

| Secret | Use WeBuddhist's? |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | No: a new upload key |
| `GOOGLE_SERVICES_JSON_BASE64`, `GOOGLE_SERVICE_INFO_PLIST_BASE64` | No: this app's own files, or commit them |
| `IOS_DIST_CERT_BASE64`, `IOS_DIST_CERT_PASSWORD`, `IOS_TEAM_ID` | Only if released from WeBuddhist's Apple account |
| `IOS_PROVISION_PROFILE_PROD_BASE64`, `IOS_PROVISION_PROFILE_PROD_WIDGET_BASE64` | No: tied to the bundle ID |
| `PLAY_SERVICE_ACCOUNT_JSON`, `APP_STORE_CONNECT_*` | Only if released from WeBuddhist's store accounts, and then with access to this app only |
| `STAGING_LIBRARY_*`, `LIBRARY_*` | As in the table above |
| `AIRBRIDGE_SDK_TOKEN` | No: its own Airbridge app, or leave empty |
| `CLOUDFLARE_*`, `TOLGEE_SYNC_API_KEY` | Not needed |

## Still pointing at WeBuddhist in the code

| What | Where | Effect |
| --- | --- | --- |
| iOS Firebase files and Google client IDs | `ios/Runner/config/`, `ios/Runner/GoogleService-Info.plist`, `ios/Flutter/*.xcconfig` | They are for `org.pecha.app`, so sign-in may fail on iOS and notifications won't arrive. Usage and crash data aren't sent (`BRAND_FIREBASE_REPORTING`) |
| iOS signing | Apple Developer account | On a device, the app ID, its `.TimerWidget` and the app groups must be registered first |
| iOS release job | `.github/workflows/build-ios.yml` | Signs `org.pecha.app`; it runs only in WeBuddhist's repo |
| App icon | `brand/highest-dhamma/icon/` | A placeholder "H" on every platform, until there is a logo |
| Android Firebase file | `android/app/src/prod/google-services.json` | Android doesn't build with this brand |
| Links to content | `lib/core/deep_linking/`, `AndroidManifest.xml`, `ios/Runner/*.entitlements` | Shared links are `webuddhist.com` links, which open the website or WeBuddhist. The app's own scheme is `highest-dhamma://`; `webuddhist://` links tapped outside the app open WeBuddhist |
| Airbridge name `webuddhist` | `android/app/build.gradle.kts`, `ios/Flutter/*.xcconfig`, `airbridge.json` | Off while the token is empty |
| Privacy policy, terms, About links | `lib/features/more/presentation/` | WeBuddhist's pages; the stores need this app's own |
| Shared wording | `lib/core/l10n/app_*.arb` | Some share texts and settings say WeBuddhist |
