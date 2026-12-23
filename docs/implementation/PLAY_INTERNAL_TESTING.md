# Android internal test on Google Play

How a Highest Dhamma test version reaches testers. The job is
`.github/workflows/play-internal.yml`: on every push to `main`, it builds
`com.webuddhist.highestdhamma` against the testing server and uploads it to the
internal testing track. Changes to docs alone don't start it. It can also be
started by hand from the Actions tab.

## Set up once

1. **Firebase.** Add an Android app for `com.webuddhist.highestdhamma` to the
   `webuddhist-app` project and commit its file as
   `android/app/src/prod/google-services.json`. The `.dev` and `.staging` IDs
   aren't needed for this build.
2. **Upload key.** Run `bash ci/scripts/create_upload_key.sh` on your computer.
   It makes the key, saves the four `ANDROID_*` secrets below, and names the
   folder to back up.
3. **Play Console.** Create the app. The ID is fixed by the first upload.
4. **Play access for the job.** Create a service account in Google Cloud, with
   the Google Play Android Developer API turned on, and invite its email in Play
   Console under Users and permissions, for this app only, with "Release apps to
   testing tracks".
5. **Backend.** `highest-dhamma` must be registered on the testing server, or
   the app opens but nothing loads and sign-in fails.

GitHub Actions secrets (Settings > Secrets and variables > Actions):

| Secret | What it is |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | The upload key; the script sets them |
| `STAGING_LIBRARY_API_KEY`, `STAGING_LIBRARY_CHANTS_TAG_ID` | Same values as `LIBRARY_API_KEY` and `LIBRARY_CHANTS_TAG_ID` in `.env.staging` |
| `PLAY_SERVICE_ACCOUNT_JSON` | The service account's JSON key; only needed to upload |

## Releasing a version

1. Merge `develop` into `main`. The job builds and uploads.
2. While Play Console still calls the app a draft, the upload arrives as a draft
   release: open Internal testing there and roll it out. After the app's first
   full publication, set the repository variable `PLAY_RELEASE_STATUS` to
   `completed`, and testers get each version with no further step.

If Google answers "Package not found" on the very first upload, add that one
`.aab` by hand from the run's files; later ones go through the job.

After the first upload, copy the SHA-1 of Play's **app signing key** from Play
Console into the Firebase Android app: Google signs what testers install with
that key, and Google sign-in fails without it.

The repository is public, so anyone signed in to GitHub can download the bundle
for the 7 days it is kept. It holds the same keys as any installed copy.
