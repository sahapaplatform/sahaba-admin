#!/usr/bin/env bash
# يعيد توليد خطوط Cairo المقتطعة اللي في assets/fonts (نفس الأسماء، فمفيش تغيير في pubspec).
#
# ليه: خطوط Cairo الكاملة ١٦٤ ك.ب × ٤ أوزان = ٦٥٨ ك.ب خام (٢٢٣ ك.ب بعد brotli) بتتحمّل من
# Firebase Hosting في كل تحميل بارد، وكانت تاني أكبر بند في الباندويدث بعد main.dart.js.
# الاقتطاع بيشيل اللغات اللي اللوحة مش بتستخدمها (يوناني/سيريلي/لاتيني موسّع...) وبيسيب
# كل نطاقات العربي + اللاتيني الأساسي + الترقيم، عشان أي بيانات مستخدم (اسم متجر، عنوان)
# تتعرض صح، والـGSUB/GPOS (تشكيل العربي) زي ما هي.
#
# التشغيل: bash tool/subset_fonts.sh   (محتاج: pip install fonttools)
set -euo pipefail
cd "$(dirname "$0")/.."
UNICODES="U+0020-007E,U+00A0-00FF,U+0600-06FF,U+0750-077F,U+08A0-08FF,U+2000-206F,U+20A0-20CF,U+2190-21FF,U+2200-22FF,U+25A0-25FF,U+FB50-FDFF,U+FE70-FEFF"
for f in Cairo-Regular Cairo-SemiBold Cairo-Bold Cairo-ExtraBold; do
  pyftsubset "assets/fonts/$f.ttf" --unicodes="$UNICODES" --layout-features='*' \
    --glyph-names --symbol-cmap --legacy-cmap --notdef-glyph --notdef-outline \
    --recommended-glyphs --name-IDs='*' --output-file="/tmp/$f.ttf"
  mv "/tmp/$f.ttf" "assets/fonts/$f.ttf"
  echo "$f: $(stat -c%s "assets/fonts/$f.ttf") bytes"
done
