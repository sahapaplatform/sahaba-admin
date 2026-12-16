#!/usr/bin/env bash
# بناء لوحة الأدمن على Vercel.
#
# Vercel ماعندهاش Flutter مثبّت، فبننزّل نفس النسخة اللي CI بيستخدمها (3.50.1)
# وبنبني بيها. نفس أمر البناء اللي في .github/workflows/firebase-live.yml:
# الافتراضيات في lib/core/config/config.dart هي الإنتاج، فمفيش dart-defines هنا.
#
# لو احتجت تبني على بيئة تانية، زوّد المتغيّرات دي في إعدادات مشروع Vercel
# (Environment Variables) ومرّرها هنا بـ--dart-define:
#   SUPABASE_URL · API_BASE · MERCHANT_BASE · TILES_BASE · ANON_KEY
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
SDK_DIR="${FLUTTER_SDK_DIR:-$PWD/.flutter-sdk}"
export PUB_CACHE="${PUB_CACHE:-$PWD/.pub-cache}"

if [ ! -x "$SDK_DIR/bin/flutter" ]; then
  echo "== تنزيل Flutter $FLUTTER_VERSION =="
  rm -rf "$SDK_DIR"
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$SDK_DIR"
fi

export PATH="$SDK_DIR/bin:$PATH"
flutter --version
flutter pub get
flutter build web --release --web-content-hash -o dist

# نفس فحص الـworkflow: لازم يطلع main.dart.<hash>.js وإلا البناء مش بالـcontent-hash.
entry="$(ls dist/main.dart.*.js 2>/dev/null | head -1)"
if [ -z "$entry" ]; then
  echo "::error::مفيش dist/main.dart.<hash>.js — البناء مش بالـweb-content-hash"
  exit 1
fi
echo "entrypoint: $entry ($(du -h "$entry" | cut -f1))"
