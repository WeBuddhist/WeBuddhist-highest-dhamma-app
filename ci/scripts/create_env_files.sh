#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Writes the .env file for ONE server, for a CI build.
#
#   bash ci/scripts/create_env_files.sh <dev|staging|prod>
#
# Every build is the same app (org.pecha.app, flavor prod). The server it talks
# to is picked by the entry file, which loads the matching .env file:
#
#   server   entry file               .env file      WeBuddhist API / library
#   dev      lib/main_dev.dart        .env.dev       dev.api      / dev.library
#   staging  lib/main_staging.dart    .env.staging   test.api     / testing.library
#   prod     lib/main_prod.dart       .env.prod      api          / library-prod
#
# ("staging" is the name of the TESTING server's files and secrets.)
#
# The server URLs are written here, not read from secrets: they are public (any
# copy of the app contains them), and a secret's value cannot be read back, so a
# stale URL secret goes unnoticed. Only the keys come from secrets, named with
# the server's prefix: DEV_*, STAGING_*, or no prefix for prod.
#
# One exception: STT_API_URL, the speech-to-text worker for voice prayer
# requests, comes from the secret of that name for both testing and prod (one
# worker serves both); dev uses the dev worker written below.
#
# pubspec.yaml lists all three .env files as assets, so all three must exist,
# but only the chosen server's file gets values. The other two are placeholders,
# so a build never carries another server's keys.
# ---------------------------------------------------------------------------
set -euo pipefail

server="${1:-}"

case "$server" in
  dev)
    prefix="DEV_"
    environment="development"
    base_api_url="https://dev.api.webuddhist.com/api/v1"
    library_api_url="https://dev.library.webuddhist.com/api"
    # Speech-to-text worker host; empty hides the voice prayer mic.
    stt_api_url="https://webuddhist-worker-dev.onrender.com"
    # The Learn tab (reels). Off: the dev API has no reel routes.
    learn_tab_enabled="false"
    ;;
  staging)
    prefix="STAGING_"
    environment="staging"
    base_api_url="https://test.api.webuddhist.com/api/v1"
    library_api_url="https://testing.library.webuddhist.com/api"
    # From the STT_API_URL secret, shared with prod.
    stt_api_url="${STT_API_URL:-}"
    # Off for this release: the tab has a bug to solve first.
    learn_tab_enabled="false"
    ;;
  prod)
    prefix=""
    environment="production"
    base_api_url="https://api.webuddhist.com/api/v1"
    # The prod library does not serve /api yet (/api/v2/texts answers 404).
    library_api_url="https://library-prod.webuddhist.com"
    # From the STT_API_URL secret, shared with testing. The store privacy
    # answers must declare voice recordings; see "Before setting STT_API_URL"
    # in lib/features/group_chat/doc/README.md.
    stt_api_url="${STT_API_URL:-}"
    # Off for this release: the tab has a bug to solve first. Before turning
    # it on, the prod API must also serve the reel routes
    # (GET /api/v2/feed/reels), or the tab shows an error.
    learn_tab_enabled="false"
    ;;
  *)
    echo "::error::Usage: create_env_files.sh <dev|staging|prod> (got '${server}')"
    exit 1
    ;;
esac

# Reads the secret <prefix><name> from the environment ("" when unset).
secret() {
  local name="${prefix}$1"
  printf '%s' "${!name:-}"
}

library_api_key="$(secret LIBRARY_API_KEY)"
chants_tag_id="$(secret LIBRARY_CHANTS_TAG_ID)"

# The testing library is a copy of prod data, so it has the same tag IDs.
if [[ -z "$chants_tag_id" && "$server" == "staging" ]]; then
  chants_tag_id="${LIBRARY_CHANTS_TAG_ID:-}"
  [[ -n "$chants_tag_id" ]] &&
    echo "::notice::STAGING_LIBRARY_CHANTS_TAG_ID is not set; using the prod chants tag (testing is a copy of prod)."
fi

# Each library rejects calls without its own key, and the chant list cannot
# load without its tag, so a build without them would ship broken. Fail here.
missing=()
[[ -z "$library_api_key" ]] && missing+=("${prefix}LIBRARY_API_KEY")
[[ -z "$chants_tag_id" ]] && missing+=("${prefix}LIBRARY_CHANTS_TAG_ID")
if (( ${#missing[@]} > 0 )); then
  echo "::error::Missing secrets for the ${server} server: ${missing[*]}"
  exit 1
fi

# Optional: without a worker the app hides the mic, so the build goes on.
stt_api_url="$(printf '%s' "$stt_api_url" | tr -d '[:space:]')"
if [[ -z "$stt_api_url" ]]; then
  echo "::notice::STT_API_URL is empty for the ${server} server; voice prayer requests are hidden."
elif [[ "$stt_api_url" != https://* ]]; then
  echo "::error::STT_API_URL must be an https:// worker host (no path)."
  exit 1
fi

# --- The chosen server's file ------------------------------------------------
{
  echo "BASE_API_URL=${base_api_url}"
  echo "LIBRARY_API_URL=${library_api_url}"
  echo "LIBRARY_CHANTS_TAG_ID=${chants_tag_id}"
  echo "LIBRARY_API_KEY=${library_api_key}"
  # One app for every server, so one URL scheme.
  echo "AUTH0_SCHEME=org.pecha.app"
  echo "AUTH0_AUDIENCE=$(secret AUTH0_AUDIENCE)"
  echo "ENVIRONMENT=${environment}"
  # PostHog stays off while the key is empty.
  echo "POSTHOG_API_KEY=$(secret POSTHOG_API_KEY)"
  echo "POSTHOG_HOST=${POSTHOG_HOST:-https://us.i.posthog.com}"
  # Clarity project id is a public identifier, not a secret. Empty (off) until
  # this app has a project of its own: WeBuddhist's must not get its sessions.
  echo "CLARITY_PROJECT_ID=${CLARITY_PROJECT_ID:-}"
  echo "CLARITY_ENABLED=$(secret CLARITY_ENABLED)"
  # Venue search; it is hidden while the key is empty.
  echo "LOCATIONIQ_TOKEN=${LOCATIONIQ_TOKEN:-}"
  # Voice prayer requests; the mic is hidden while this is empty.
  echo "STT_API_URL=${stt_api_url}"
  # The Learn tab in the bottom bar; not a secret, so set above per server.
  echo "LEARN_TAB_ENABLED=${learn_tab_enabled}"
} > ".env.${server}"

# --- Placeholders for the other two servers ----------------------------------
for other in dev staging prod; do
  [[ "$other" == "$server" ]] && continue
  echo "# Not used: this build talks to the ${server} server." > ".env.${other}"
done

# Only names and URLs go to the log, never key values.
set_or_empty() { [[ -n "$1" ]] && echo "set" || echo "empty"; }
summary="$(cat <<EOF
### Server: ${server}

| Setting | Value |
| --- | --- |
| Entry file | \`lib/main_${server}.dart\` |
| WeBuddhist API | ${base_api_url} |
| Library API | ${library_api_url} |
| Speech-to-text worker (\`STT_API_URL\`) | $( [[ -n "$stt_api_url" ]] && echo "set" || echo "empty (mic hidden)") |
| Learn tab (\`LEARN_TAB_ENABLED\`) | ${learn_tab_enabled} |
| Library key (\`${prefix}LIBRARY_API_KEY\`) | set |
| PostHog key (\`${prefix}POSTHOG_API_KEY\`) | $(set_or_empty "$(secret POSTHOG_API_KEY)") |
EOF
)"
echo "$summary"
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  echo "$summary" >> "$GITHUB_STEP_SUMMARY"
fi
