#!/usr/bin/env bash
# اختبارات قاعدة البيانات بتاعة sahaba-admin.
#
# الاختبارات نفسها مش فى المستودع (قرار: مفيش باك اند ولا SQL على GitHub). أصلها فى
# Supabase Storage: bucket خاص "db-tests" على مشروع الـstaging، وكل نسخة باسم ثابت
# مابيتغيّرش أبدًا. السكريبت ده بينزّل النسخة اللى اسمها تحت، بيتأكد من الـsha256، بيفكها
# فى مجلد مؤقت برّه المستودع، وبعدين بيشغّل الـrunner بتاعها.
#
#   SUPABASE_MANAGEMENT_TOKEN=... bash tool/db_tests.sh fetch
#   SUPABASE_MANAGEMENT_TOKEN=... bash tool/db_tests.sh run
#   bash tool/db_tests.sh all
#
# الاعتبارات اللى لازم تفضل صح:
#  - مفيش أى مفتاح بيتطبع ولا بيتكتب فى ملف: مفتاح service_role بيتقرا فى متغير بس،
#    وبينزل بيه الملف من الـStorage.
#  - نسخة جديدة = object جديد باسم جديد + تحديث السطرين تحت فى نفس الكوميت.
#    ممنوع تعديل object موجود، عشان اللى شغّال على نسخة مايتغيّرش تحته.
#  - لو الـsha مش مطابق، الـCI بيقف برسالة واضحة بدل ما يشغّل حاجة تانية.
set -euo pipefail

ARCHIVE_BUCKET="${DB_ARCHIVE_BUCKET:-db-tests}"
# v87 (١٦ ديسمبر ٢٠٢٦): + التنضيف المضمون لهارنس db-e2e (sahaba-db#165): full_cleanup في أول كل ران
# و--cleanup-only، شرط محافظة في اختيار المتجر، ونطاق التنضيف بقى أي متجر is_test.
# v86 (١٦ ديسمبر ٢٠٢٦): + إصلاح هارنس db-e2e (sahaba-db#164): اختيار متجر can_take_orders وفيه ٣ أصناف،
# تأمين اشتراك اختبار في الـpre-flight، وشيل probe الـGET على /api/quote (راوت مش موجود).
# v85 (١٦ ديسمبر ٢٠٢٦): أول أرشيف متولّد من الريبو **بالكامل** — مساعدات db-e2e بقت في tests/e2e
# بعد sahaba-db#163، فمفيش carry من أرشيف قديم خلاص. 120 متولّد من مانيفست الريبو وقت البناء.
# v84 (١٦ ديسمبر ٢٠٢٦): أول أرشيف سليم — v83 كان لسه بيحزم 120 متبدّل؛ #162 صلّح الملفين والبناء بقى يولّدهم.
# v83 (١٦ ديسمبر ٢٠٢٦): الأرشيف اتولّد بالسكريبت الجديد sahaba-db/db/tools/build_archive.py من main cd5c32f
# (بعد دمج sahaba-db#161). الفرق عن v82: اختبار 120 بيتولّد من مانيفست الريبو وقت البناء بدل نسخة محفوظة —
# v82 فشل بـDRIFT وهمي على private.public_restaurants بعد ما #156 غيّر المانيفست وما اتولّدش 120 تاني.
# v82 كان من main 19fdc55
# (حتمي: نفس الشجرة = نفس البايتات). فيه: تيستات 138/139 (حارس الفلوس) و120 متولّد من مانيفست main،
# وrun_e2e.sh المصلَّح من الريبو، وdb/migration_versions.txt ١٩٣ سطر. 139 متعلّم `-- @skip` لحد ما
# ميجريشن text_en (#155) ينزل، فالنتيجة على الستيدج: ok=52 · skip=2 · fail=0.
# السبب: v80/v81 قعدوا من ١٣–١٤ ديسمبر، فجوب db-tests بقى يقيس بأرشيف قديم وفشل على كوميت مالوش
# علاقة بالداتابيز وقفل بوابة النشر (١٦ ديسمبر).

# v80 (١٣ ديسمبر ٢٠٢٦): الأرشيف اتعاد بناؤه من sahaba-db main 28c38c3 — +ميجريشن 20261212120000_gateway_pct_3
# (رسوم البوابة ٣٪، قرار أحمد ١٢ ديسمبر) · تيست 131 بقى يتوقع 3% والقيم المشتقة (6.00 · 4.00 · 5.70)
# وseed/staging_seed.sql fees.gateway_pct = 3 · المانيفست من main · db/migration_versions.txt ١٩٢ سطر.
# ده اللي بيرجّع db-tests أخضر بعد ما الميجريشن غيّر القيمة على الستيدج والتيست كان لسه على 2.75.
# v79 (١٢ ديسمبر ٢٠٢٦): الأرشيف اتعاد بناؤه من sahaba-db main 3fcaea3 — +ميجريشن 20261212100000_money_reports_exclude_test_orders
# (أوردرات التجربة تخرج من تقارير الفلوس) · المانيفست من main (212 دالة، وproject_ref اتصحّح للإنتاج) · +تيست 136 و120 متولّد من المانيفست الجديد.
# ده اللي بيرجّع 120_function_manifest_test أخضر: الستيدج كان مطابق للمانيفست الجديد والأرشيف كان لسه على القديم.
# v78 (١٢ ديسمبر ٢٠٢٦): الأرشيف بقى متولّد من sahaba-db main بالكامل — التيستات (٥٠) وrun.sh وseed/staging_seed.sql
# وstaging_lock.sh بقوا في الريبو (PR #143 · merge 596187f)، فمفيش تيست بيعيش بره الريبو خلاص. الـ10 اللي كانوا
# فاشلين اتظبطوا على سلوك ١١ ديسمبر (أكواد الهاش · أسباب عدم الترشيح المحددة)، ونتيجة التشغيل على الستيدج: ok=50 fail=0.
# v77 (١٢ ديسمبر ٢٠٢٦): الأرشيف اتعاد بناؤه من sahaba-db main 481e5a9 — +7 ميجريشنز (20261209030000 courier_pay_parts_from_ledger
# · 20261209054000 store_codes_reception_unique · 20261210100000 audit_restaurant_identity_fields · 20261210110000 revoke_execute_private_guard
# · 20261210120000 courier_release_closed_order · 20261211000000 set_order_status_cash_no_courier · 20261211050000 order_codes_hash)،
# وdb/migration_versions.txt بقى 190 سطر، والمانيفست من main عند 212 دالة، و+10 تيستات (103 · 124 · 125 · 129–135) وتحديث 126/127/128/120.
# 126 بقى TEST_OK_ROLLBACK مع احتياطي إحداثيات المتجر — قبل كده كان بيرمي SKIP والجوب بيفشل.
# v76 (١٠ ديسمبر ٢٠٢٦): أرشيف جديد فيه ميجريشن 20261210030000_couriers_session_epoch («جهاز واحد للمندوب»:
# couriers.session_epoch + courier_me ترجّع ep) · المانيفست و120 مولّدين منه — عشان db-archive-guard على sahaba-db.
# v75 (١٠ ديسمبر ٢٠٢٦): أرشيف جديد فيه ميجريشن 20261210020000 (اللى كان ناقص فى v74) — عشان db-archive-guard على sahaba-db main 70ebc44.
# v74 (١٠ ديسمبر ٢٠٢٦): الأرشيف بقى فيه 20261209190000_merchant_reports_exclude_test_orders و 20261210010000_courier_documents،
# والمانيفست اتولّد من main عند 210 دالة (شيل private.stamp_is_test_from_restaurant اللي مش موجود على الستيدج).
# v73 (٩ ديسمبر ٢٠٢٦): ميجريشن 20261209180000 (اختيار الاشتراك الساري وقت الأوردر) غيّر book_order_billing_for → 489dbfae، والأرشيف v73 فيه القيمة الجديدة.
# v81 (١٤ ديسمبر ٢٠٢٦): مانيفست لكل بيئة (sahaba-db PR #151) — الأرشيف فيه db/functions/manifest.staging.json
# وdb/tests/120_function_manifest_test.staging.sql، وdb/tests/run.sh بقى يختار مانيفست البيئة من SUPABASE_URL
# ويقف بـMANIFEST_ENV_MISMATCH لو الملف بتاع بيئة تانية. مفيش ميجريشن جديد ومفيش تغيير في أي تيست تاني.
ARCHIVE_OBJECT="${DB_ARCHIVE_OBJECT:-sahaba-admin-db-2026-12-16-v87.zip}"
ARCHIVE_SHA256="${DB_ARCHIVE_SHA256:-1b7d4b5ecc09895acefa4770c7018ffb619c59947ad4df74aa856123dc246b44}"
STAGING_URL="https://pwwixjkpgworyhprkakh.supabase.co"
STAGING_REF="pwwixjkpgworyhprkakh"
WORK="${DB_TESTS_DIR:-${RUNNER_TEMP:-/tmp}/sahaba-db-tests}"

log() { printf '%s\n' "$*" >&2; }

# مفتاح service_role بيتقرا فى متغير، ومش بيتطبع ولا بيتكتب فى أى ملف.
service_role_key() {
  curl -sS -H "Authorization: Bearer $SUPABASE_MANAGEMENT_TOKEN" \
    "https://api.supabase.com/v1/projects/$STAGING_REF/api-keys?reveal=true" \
    | jq -r 'if type=="array" then (.[] | select((.name//"")=="service_role") | (.api_key//.value)) else empty end' \
    | head -1
}


check_migration_versions() {
  # 2026-12-08: رقم ميجريشن مكرر = تعارض صامت (حصل فعلاً: ملفين بـ20261208220000).
  local f="$WORK/src/db/migration_versions.txt" bad="" v
  [ -f "$f" ] || return 0
  # 2026-12-08: التعارضان القديمان (20261208170000 · 20261208190000) اترقّموا من جديد،
  # فمافيش استثناءات: أي رقم متكرر = أحمر.
  for v in $(cut -f1 "$f" | sort | uniq -d); do
    bad="$bad $v"
  done
  if [ -n "$bad" ]; then
    for v in $bad; do
      log "FAILED: رقم ميجريشن مكرر $v: $(awk -F'\t' -v v="$v" '$1==v{printf "%s ", $2}' "$f")"
    done
    log "  رقم واحد = ملف واحد. رقّم الملف الجديد على رقم فاضي."
    return 1
  fi
  log "migration versions ok: $(wc -l < "$f") ملف، صفر تعارض جديد"
}

fetch() {
  : "${SUPABASE_MANAGEMENT_TOKEN:?SUPABASE_MANAGEMENT_TOKEN is required to read the archive}"
  command -v jq >/dev/null || { log "jq is required"; return 1; }
  command -v unzip >/dev/null || { log "unzip is required"; return 1; }
  mkdir -p "$WORK"
  local sr; sr="$(service_role_key)"
  if [ -z "$sr" ]; then
    log "FAILED: could not read the staging service_role key with SUPABASE_MANAGEMENT_TOKEN."
    log "  the archive is $ARCHIVE_BUCKET/$ARCHIVE_OBJECT in Supabase Storage; nothing was downloaded."
    return 1
  fi
  if ! curl -sSL --fail -o "$WORK/archive.zip" -H "Authorization: Bearer $sr" \
      "$STAGING_URL/storage/v1/object/$ARCHIVE_BUCKET/$ARCHIVE_OBJECT"; then
    log "FAILED: could not download $ARCHIVE_BUCKET/$ARCHIVE_OBJECT from Supabase Storage."
    log "  check the object name in DB_ARCHIVE_OBJECT and that the bucket still exists."
    return 1
  fi
  local got; got=$(sha256sum "$WORK/archive.zip" | awk '{print $1}')
  if [ "$got" != "$ARCHIVE_SHA256" ]; then
    log "archive changed: sha256 $got, expected $ARCHIVE_SHA256."
    log "If a new version is intended, upload it under a NEW object name and update"
    log "DB_ARCHIVE_OBJECT and DB_ARCHIVE_SHA256 in tool/db_tests.sh in the same commit."
    return 1
  fi
  rm -rf "$WORK/src"; mkdir -p "$WORK/src"
  unzip -q -o "$WORK/archive.zip" -d "$WORK/src"
  [ -f "$WORK/src/db/tests/run.sh" ] || { log "archive has no db/tests/run.sh"; return 1; }
  check_migration_versions || return 1
  log "archive ok: $got ($ARCHIVE_BUCKET/$ARCHIVE_OBJECT)"
  log "  repo:     $(sed -n 's/^Repo: //p' "$WORK/src/MANIFEST.txt")"
  log "  commit:   $(sed -n 's/^Commit: //p' "$WORK/src/MANIFEST.txt")"
  log "  archived: $(sed -n 's/^Archived: //p' "$WORK/src/MANIFEST.txt")"
  log "  files:    $(find "$WORK/src" -type f | wc -l) unpacked ($(sed -n 's/^Files: //p' "$WORK/src/MANIFEST.txt") in MANIFEST)"
}

run() {
  : "${SUPABASE_MANAGEMENT_TOKEN:?SUPABASE_MANAGEMENT_TOKEN is required}"
  [ -f "$WORK/src/db/tests/run.sh" ] || { log "run 'fetch' first (nothing unpacked in $WORK/src)"; return 1; }
  check_migration_versions || return 1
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
