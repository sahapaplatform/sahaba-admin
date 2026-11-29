# menue-admin

لوحة تحكم منصة Menue (Flutter Web). بتكلم الباك إند عن طريق admin API فقط.

## الشاشات
نظرة عامة، الطلبات، المطاعم (تشغيل/إيقاف، الاشتراك، كود تطبيق المطعم)، المنيو، الخطط، المدفوعات، سجل العمليات.

## البناء والنشر
فلاتر مش بيتبنى على Vercel، فالبناء بيتم محليا وبنرفع النتيجة في `dist/`:

    flutter build web --release --no-tree-shake-icons
    rm -rf dist && cp -r build/web dist

Vercel بيخدم `dist/` كملفات ثابتة (شوف vercel.json).

الدخول بحساب أدمن Supabase Auth موجود في جدول private.platform_admins.

## سكربت البناء
    ./tool/build_web.sh

بيعمل البناء، ويطفي الـ service worker (tool/strip_sw.py) عشان الموبايل مايفضلش على نسخة قديمة متخزنة، وبعدين ينسخ الناتج في `dist/`.

## ملاحظة على الـ CSP
الـ CSP في `vercel.json` لازم يسمح بـ `'unsafe-inline'` في `script-src`، لأن Flutter بيحقن سكريبت inline عشان يشغّل التطبيق. لو اتشال، الصفحة بتفضل على شاشة "جاري التحميل" ومابتفتحش. و`fonts.gstatic.com` لازم يكون في `connect-src` و`font-src` لأن Flutter بينزّل خطوط الحروف العربية من هناك.
