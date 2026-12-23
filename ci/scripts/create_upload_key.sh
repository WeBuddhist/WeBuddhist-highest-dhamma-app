#!/usr/bin/env bash
# Makes this app's Google Play upload key and stores it as GitHub Actions
# secrets. Run it once, on your own computer:
#
#   bash ci/scripts/create_upload_key.sh
#
# Needs keytool (comes with Java or Android Studio), openssl, and the GitHub
# CLI signed in (gh auth login). It never prints the password. Back up the
# folder it names: every later version must be signed with the same key.
set -euo pipefail

repo="${REPO:-WeBuddhist/WeBuddhist-highest-dhamma-app}"
dir="${KEY_DIR:-$HOME/highest-dhamma-upload-key}"
key_alias="upload"

keytool_bin="keytool"
studio="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
[[ -x "$studio" ]] && keytool_bin="$studio"

if [[ -e "$dir" ]]; then
  echo "$dir already exists. Not replacing a key that may be in use." >&2
  exit 1
fi
if [[ "${SKIP_GITHUB:-}" != "1" ]]; then
  gh secret list --repo "$repo" > /dev/null
fi

umask 077
mkdir -p "$dir"
openssl rand -hex 24 > "$dir/password.txt"
KEY_PASS="$(cat "$dir/password.txt")"
export KEY_PASS

"$keytool_bin" -genkeypair -keystore "$dir/upload-keystore.jks" \
  -storetype PKCS12 -alias "$key_alias" -keyalg RSA -keysize 2048 \
  -validity 10000 -dname "CN=Highest Dhamma" -storepass:env KEY_PASS

if [[ "${SKIP_GITHUB:-}" != "1" ]]; then
  base64 < "$dir/upload-keystore.jks" | tr -d '\n' |
    gh secret set ANDROID_KEYSTORE_BASE64 --repo "$repo"
  # A PKCS12 file has one password, for the file and the key.
  printf '%s' "$KEY_PASS" | gh secret set ANDROID_KEYSTORE_PASSWORD --repo "$repo"
  printf '%s' "$KEY_PASS" | gh secret set ANDROID_KEY_PASSWORD --repo "$repo"
  printf '%s' "$key_alias" | gh secret set ANDROID_KEY_ALIAS --repo "$repo"
fi

echo "Done. Back up this folder somewhere private: $dir"
