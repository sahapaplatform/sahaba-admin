#!/usr/bin/env bash
# Build the admin app and publish it into dist/ (Vercel serves dist/ as static files).
set -euo pipefail
cd "$(dirname "$0")/.."
flutter build web --release --no-tree-shake-icons
python3 tool/strip_sw.py build/web/flutter_bootstrap.js
rm -rf dist
cp -r build/web dist
echo "build_web: dist/ updated"
