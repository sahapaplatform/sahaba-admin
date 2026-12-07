#!/usr/bin/env bash
# سيناريوهات الفوترة الحية (e2e) على الـstaging.
#
# السيناريوهات نفسها مش فى المستودع (قرار: مفيش باك اند على GitHub). أصلها فى نفس أرشيف Drive
# بتاع اختبارات الداتابيز، والسكريبت ده بينزّلها بنفس طريقة tool/db_tests.sh (نفس الـid ونفس
# الـsha256، من غير نسخة تانية من الأرقام)، وبعدين بيشغّل الـrunner بتاعها من برّه المستودع.
#
#   SA='<service account json>' bash tool/db_e2e.sh fetch
#   SUPABASE_MANAGEMENT_TOKEN=... bash tool/db_e2e.sh run
#   bash tool/db_e2e.sh all
#
# الـrunner بيرفض أى مشروع غير pwwixjkpgworyhprkakh بالاسم، والطلبات كلها بتتعمل على متجر
# الاختبار رقم 11 بس (اللى الـseed بتاع الاختبارات بيجهّزه).
set -euo pipefail

WORK="${DB_TESTS_DIR:-${RUNNER_TEMP:-/tmp}/sahaba-db-tests}"
STAGING_URL="https://pwwixjkpgworyhprkakh.supabase.co"
log() { printf '%s\n' "$*" >&2; }

fetch() {
  bash tool/db_tests.sh fetch
  [ -f "$WORK/src/db/tests/e2e/run_e2e.sh" ] || { log "the archive has no db/tests/e2e/run_e2e.sh"; return 1; }
}

run() {
  : "${SUPABASE_MANAGEMENT_TOKEN:?SUPABASE_MANAGEMENT_TOKEN is required}"
  [ -f "$WORK/src/db/tests/e2e/run_e2e.sh" ] || { log "run 'fetch' first (nothing unpacked in $WORK/src)"; return 1; }
  # run_e2e.sh refuses anything but the staging ref by name, so this cannot reach production.
  SUPABASE_URL="$STAGING_URL" SUPABASE_MANAGEMENT_TOKEN="$SUPABASE_MANAGEMENT_TOKEN" \
    bash "$WORK/src/db/tests/e2e/run_e2e.sh"
}

case "${1:-all}" in
  fetch) fetch ;;
  run)   run ;;
  all)   fetch; run ;;
  *)     log "usage: $0 [fetch|run|all]"; exit 2 ;;
esac
