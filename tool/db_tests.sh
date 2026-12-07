#!/usr/bin/env bash
# اختبارات قاعدة البيانات بتاعة sahaba-admin.
#
# الاختبارات نفسها مش فى المستودع (قرار: مفيش باك اند على GitHub). أصلها فى أرشيف Drive خاص،
# والسكريبت ده بينزّلها بحساب الخدمة اللى فى المتغير SA، بيفكها فى مجلد مؤقت برّه المستودع،
# بيتأكد إنها هى هى من MANIFEST.txt، وبعدين بيشغّل الـrunner بتاعها.
#
#   SA='<service account json>' bash tool/db_tests.sh fetch
#   SUPABASE_MANAGEMENT_TOKEN=... bash tool/db_tests.sh run
#   bash tool/db_tests.sh all
#
# الاعتبارات اللى لازم تفضل صح:
#  - الملف على Drive لازم يبقى متشارك مع sahaba-fcm@sahaba-cloud.iam.gserviceaccount.com (قارئ).
#  - Google Drive API لازم يبقى مفعّل فى مشروع sahaba-cloud.
#  - لو حد غيّر الأرشيف، السطر DB_ARCHIVE_SHA256 تحت لازم يتغيّر معاه، وإلا الـCI هيقف
#    ويقول إن الملف اتغيّر.
set -euo pipefail

ARCHIVE_ID="${DB_ARCHIVE_ID:-1E0VNlYFzXWYlwK4sQud541dZ6RkQpURV}"
ARCHIVE_SHA256="${DB_ARCHIVE_SHA256:-0d0238f9a3c36e4a5c38ae2aa124bd06a43fdfbcbb8a1d174da5fc654123c811}"
STAGING_URL="https://pwwixjkpgworyhprkakh.supabase.co"
WORK="${DB_TESTS_DIR:-${RUNNER_TEMP:-/tmp}/sahaba-db-tests}"

log() { printf '%s\n' "$*" >&2; }

fetch() {
  : "${SA:?SA (service account JSON) is required to read the archive}"
  command -v jq >/dev/null || { log "jq is required"; return 1; }
  command -v openssl >/dev/null || { log "openssl is required"; return 1; }

  mkdir -p "$WORK"
  local sa="$WORK/sa.json" key="$WORK/key.pem"
  printf '%s' "$SA" > "$sa"
  local email kid; email=$(jq -r .client_email "$sa"); kid=$(jq -r .private_key_id "$sa")
  jq -r .private_key "$sa" > "$key"

  local b64url iat exp h c sig tok
  b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
  iat=$(date +%s); exp=$((iat + 3600))
  h=$(printf '{"alg":"RS256","typ":"JWT","kid":"%s"}' "$kid" | b64url)
  c=$(jq -nc --arg i "$email" --arg s "https://www.googleapis.com/auth/drive.readonly" \
        --argjson a "$iat" --argjson e "$exp" \
        '{iss:$i,scope:$s,aud:"https://oauth2.googleapis.com/token",iat:$a,exp:$e}' | b64url)
  sig=$(printf '%s' "$h.$c" | openssl dgst -sha256 -sign "$key" -binary | b64url)
  tok=$(curl -sS -X POST https://oauth2.googleapis.com/token \
        -d grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer \
        -d "assertion=$h.$c.$sig" | jq -r '.access_token // empty')
  [ -n "$tok" ] || { log "could not get a Google access token for $email"; return 1; }
  rm -f "$key" "$sa"

  curl -sSL --fail -o "$WORK/archive.zip" -H "Authorization: Bearer $tok" \
    "https://www.googleapis.com/drive/v3/files/$ARCHIVE_ID?alt=media" \
    || { log "could not download the archive (is it still shared with $email?)"; return 1; }

  local got; got=$(sha256sum "$WORK/archive.zip" | awk '{print $1}')
  if [ "$got" != "$ARCHIVE_SHA256" ]; then
    log "archive changed: sha256 $got, expected $ARCHIVE_SHA256."
    log "If the new archive is intended, update DB_ARCHIVE_SHA256 in tool/db_tests.sh."
    return 1
  fi

  rm -rf "$WORK/src"; mkdir -p "$WORK/src"
  unzip -q -o "$WORK/archive.zip" -d "$WORK/src"
  [ -f "$WORK/src/db/tests/run.sh" ] || { log "archive has no db/tests/run.sh"; return 1; }

  log "archive ok: $(sha256sum "$WORK/archive.zip" | awk '{print $1}')"
  log "  repo:    $(sed -n 's/^Repo: //p' "$WORK/src/MANIFEST.txt")"
  log "  commit:  $(sed -n 's/^Commit: //p' "$WORK/src/MANIFEST.txt")"
  log "  archived: $(sed -n 's/^Archived: //p' "$WORK/src/MANIFEST.txt")"
  log "  files:   $(find "$WORK/src" -type f | wc -l) unpacked ($(sed -n 's/^Files: //p' "$WORK/src/MANIFEST.txt") in MANIFEST)"
}

run() {
  : "${SUPABASE_MANAGEMENT_TOKEN:?SUPABASE_MANAGEMENT_TOKEN is required}"
  [ -f "$WORK/src/db/tests/run.sh" ] || { log "run 'fetch' first (nothing unpacked in $WORK/src)"; return 1; }
  # run.sh refuses anything but the staging ref by name, so this cannot reach production.
  SUPABASE_URL="$STAGING_URL" SUPABASE_MANAGEMENT_TOKEN="$SUPABASE_MANAGEMENT_TOKEN" \
    bash "$WORK/src/db/tests/run.sh"
}

case "${1:-all}" in
  fetch) fetch ;;
  run)   run ;;
  all)   fetch; run ;;
  *)     log "usage: $0 [fetch|run|all]"; exit 2 ;;
esac
