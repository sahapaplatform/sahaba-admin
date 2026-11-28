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
