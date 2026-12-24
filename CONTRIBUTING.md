# Contributing to Highest Dhamma

## Branches

- Branch from `develop` and open every pull request to `develop`, never to
  `main`.
- `main` changes only by merging `develop` into it.
- A new feature goes behind its own `BRAND_FEATURE_*` switch, off for WeBuddhist
  ([AGENTS.md](AGENTS.md#brands)), so it can be offered to the WeBuddhist app too.

## Pulling updates from WeBuddhist

WeBuddhist's fixes and features arrive by merging its `develop` into ours:

```sh
git remote add upstream https://github.com/WeBuddhist/WeBuddhist-app.git   # once
git fetch upstream
git switch develop && git pull
git switch -c chore/pull-webuddhist
git merge upstream/develop
git push -u origin chore/pull-webuddhist
```

Open the pull request to this repo's `develop` (GitHub may suggest WeBuddhist's),
and merge it with a merge commit, not a squash, so the next update merges cleanly.

## Releases

Android releases come from `.github/workflows/android-release.yml`, which works
like WeBuddhist's release workflow. What it needs:
[ANDROID_RELEASES.md](docs/implementation/ANDROID_RELEASES.md). There is no iPhone
release yet; WeBuddhist's own workflows run only in its repo.

## Versioning (automatic — don't edit the version by hand)

CI bumps the app version from your **commit messages** / **branch names**:

| Bump | Commit starts with | or branch named |
| --- | --- | --- |
| **major** (`3.0.0`) | `feat!:` · `fix!:` · a `BREAKING CHANGE:` footer | `breaking/…` · `major/…` |
| **minor** (`2.10.0`) | `feat:` | `feat/…` · `feature/…` |
| **patch** (`2.9.3`) | anything else (`fix:`, `chore:`, …) | anything else |

**No convention → patch.** That's the only rule you need.

While the app is in early development, every test build is `0.1.0`, from
`pubspec.yaml`; only the build number goes up. When the app is ready for its first
public release, set `version: 1.0.0+1` there by pull request to `develop`. After
the first release tag, the next version is counted from the last tag. When pulling
WeBuddhist's updates, keep our `version:` line in `pubspec.yaml`.

### How a change reaches users

There is one app, `com.webuddhist.highestdhamma`. Which server a build talks to is
picked by its entry file (always `--flavor prod`):

| Server | Entry file | When |
| --- | --- | --- |
| dev | `lib/main_dev.dart` | on your computer |
| testing | `lib/main_staging.dart` | merge to `main` → Play internal testing |
| prod | `lib/main_prod.dart` | push a `vX.Y.Z` tag → Play production |

1. Merge to **`develop`**: tests only, no app build.
2. Merge `develop` into **`main`**: CI bumps the version (commits it to `main`),
   builds against the **testing** server and uploads to the Play internal
   testing track. Several merges before a release keep the same pending version;
   it only goes up when a bigger change lands. The build number goes up each time.
3. When testing passes, tag **the commit CI built**. The run summary of the
   testing build prints the exact commands:

   ```sh
   git fetch origin
   git tag -a v1.0.0 <commit> -m "What's new in this version"
   git push origin v1.0.0
   ```

   The tag must be annotated, match the version in `pubspec.yaml` at that
   commit, and be on `main`, or the release stops before building. Its message
   (500 characters at most, Google Play's limit) becomes the "What's new" text
   in Google Play and the GitHub Release.
4. The tag build talks to the **prod** server and goes to Google Play production.
