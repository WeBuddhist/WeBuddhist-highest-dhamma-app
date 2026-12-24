# Android releases on Google Play

How a Highest Dhamma version reaches testers and the public. The job is
`.github/workflows/android-release.yml`:

| Trigger | Server | Goes to |
| --- | --- | --- |
| merge `develop` into `main` | testing | internal testing track |
| push a `vX.Y.Z` tag | prod | Play production, and a GitHub Release |

Changes to docs alone don't start it. A testing build can also be started by hand
from the Actions tab. How versions are numbered and how to push the tag:
[CONTRIBUTING.md](../../CONTRIBUTING.md#versioning-automatic-dont-edit-the-version-by-hand).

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
   testing tracks" and "Release to production".
5. **Backend.** `highest-dhamma` must be registered on the testing server, or
   the app opens but nothing loads and sign-in fails. A public release also needs
   it on the production server; the job stops if it isn't there.

GitHub Actions secrets (Settings > Secrets and variables > Actions):

| Secret | What it is |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | The upload key; the script sets them |
| `PLAY_SERVICE_ACCOUNT_JSON` | The service account's JSON key; only needed to upload |
| `STAGING_LIBRARY_API_KEY`, `STAGING_LIBRARY_CHANTS_TAG_ID` | Testing: same values as `LIBRARY_API_KEY` and `LIBRARY_CHANTS_TAG_ID` in `.env.staging` |
| `LIBRARY_API_KEY`, `LIBRARY_CHANTS_TAG_ID` | Public release: the values from `.env.prod` |
| `LOCATIONIQ_TOKEN` | Optional: venue search, hidden without it |

## While Play Console calls the app a draft

Google then accepts only draft releases from the job, so open the track in Play
Console and roll each one out there. After the app's first full publication, set
the repository variable `PLAY_RELEASE_STATUS` to `completed`. From then on testers
get each version with no further step, and a release tag goes to everyone.

If Google answers "Package not found" on the very first upload, add that one
`.aab` by hand from the run's files; later ones go through the job.

After the first upload, copy the SHA-1 and SHA-256 of Play's **app signing key**
from Play Console into the Firebase Android app: Google signs what testers
install with that key, and Google and phone sign-in fail without it.

The repository is public, so anyone signed in to GitHub can download the bundle
for the 7 days it is kept. It holds the same keys as any installed copy.
