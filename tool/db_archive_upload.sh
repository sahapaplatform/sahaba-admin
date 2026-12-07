#!/usr/bin/env bash
# نسخة واحدة: بتنقل أرشيف الاختبارات من Drive لـSupabase Storage (bucket خاص، اسم ثابت).
# بتشتغل مرة واحدة وقت الترحيل؛ بعد كده tool/db_tests.sh بيقرا من الـStorage بس.
#
#   SA='<service account json>' SUPABASE_MANAGEMENT_TOKEN=... bash tool/db_archive_upload.sh <object-name>
#
# ممنوع تطبع أى مفتاح: مفتاح service_role بيتقرا فى متغير ومش بيتكتب فى أى لوج أو ملف.
set -euo pipefail

OBJECT="${1:-sahaba-admin-db-2026-12-07.zip}"
BUCKET="db-tests"
REF="pwwixjkpgworyhprkakh"
SUPA="https://$REF.supabase.co"
WORK="${RUNNER_TEMP:-/tmp}/sahaba-db-tests"

log() { printf '%s\n' "$*" >&2; }

: "${SUPABASE_MANAGEMENT_TOKEN:?SUPABASE_MANAGEMENT_TOKEN is required}"
: "${SA:?SA (service account JSON) is required, the archive still lives on Drive}"

# 1) نزّل النسخة المطلوبة من Drive (بتتحقق من الـsha بنفسها)
log "fetching the archive from Drive: file $DB_ARCHIVE_ID"
: "${DB_ARCHIVE_ID:?DB_ARCHIVE_ID is required (the Drive file to migrate)}"
: "${DB_ARCHIVE_SHA256:?DB_ARCHIVE_SHA256 is required (its sha256)}"
bash tool/db_tests.sh fetch
src="$WORK/archive.zip"
[ -f "$src" ] || { log "no archive.zip after fetch"; exit 1; }
sha="$(sha256sum "$src" | awk '{print $1}')"
log "archive sha256: $sha"

# 2) مفتاح service_role من الـmanagement API (فى متغير، مش بيتطبع)
sr="$(curl -sS -H "Authorization: Bearer $SUPABASE_MANAGEMENT_TOKEN" \
  "https://api.supabase.com/v1/projects/$REF/api-keys?reveal=true" \
  | jq -r 'if type=="array" then (.[] | select((.name//"")=="service_role") | (.api_key//.value)) else empty end' | head -1)"
[ -n "$sr" ] || { log "could not read the staging service_role key"; exit 1; }

# 3) الـbucket (409 = موجود بالفعل، وده تمام)
code="$(curl -sS -o "$WORK/bucket.json" -w '%{http_code}' -X POST \
  "$SUPA/storage/v1/bucket" \
  -H "Authorization: Bearer $sr" -H 'Content-Type: application/json' \
  -d "{\"id\":\"$BUCKET\",\"name\":\"$BUCKET\",\"public\":false}")"
log "bucket $BUCKET -> $code (200 = created, 400/409 = already there)"
[ "$code" = "200" ] || [ "$code" = "400" ] || [ "$code" = "409" ] || { log "bucket create failed: $(head -c 200 "$WORK/bucket.json")"; exit 1; }

# 4) ارفع باسم ثابت. x-upsert: false يعنى مستحيل يكتب فوق نسخة موجودة.
code="$(curl -sS -o "$WORK/up.json" -w '%{http_code}' -X POST \
  "$SUPA/storage/v1/object/$BUCKET/$OBJECT" \
  -H "Authorization: Bearer $sr" -H 'Content-Type: application/zip' \
  -H 'x-upsert: false' --data-binary @"$src")"
log "upload $BUCKET/$OBJECT -> $code"
if [ "$code" != "200" ]; then
  log "upload refused: $(head -c 300 "$WORK/up.json")"
  log "(409 means that name already exists and is left untouched, which is the point)"
  exit 1
fi

# 5) نزّله تانى من الـStorage وقارن الـsha — دليل إن اللى اترفع هو هو اللى هيتنزّل
curl -sSL --fail -o "$WORK/roundtrip.zip" -H "Authorization: Bearer $sr" \
  "$SUPA/storage/v1/object/$BUCKET/$OBJECT" || { log "could not download the uploaded object"; exit 1; }
got="$(sha256sum "$WORK/roundtrip.zip" | awk '{print $1}')"
log "storage roundtrip sha256: $got"
[ "$got" = "$sha" ] || { log "roundtrip mismatch"; exit 1; }
log "OK: pin DB_ARCHIVE_OBJECT=$OBJECT and DB_ARCHIVE_SHA256=$sha"
