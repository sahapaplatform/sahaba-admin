# سحابة — لوحة تحكم الأدمن (menue-admin)

لوحة الأدمن (Flutter Web). الأدمن بس هو اللي بيدير المطاعم والمنيوهات والأسعار والكوبونات.

## هيكل الكود

```
lib/
  main.dart                     تشغيل التطبيق وتمهيد الجلسة بس
  core/                         الطبقة المشتركة
    api.dart                    عميل الـ API والجلسة (تسجيل دخول/خروج/توكن)
    config.dart                 عنوان الـ API
    common.dart                 ألوان البراند وودجتس مشتركة (PageHeader, Loader, chips...)
    forms.dart                  حقول الصور (اختيار/ضغط/رفع)
    compress.dart               ضغط الصور قبل الرفع
  features/                     كل قسم في اللوحة = مجلد لوحده
    auth/                       login_page + reset_password_page
    shell/                      الهيكل: القائمة الجانبية والتنقل بين الأقسام
    overview/ orders/ menu/ modifiers/ coupons/ zones/ locations/
    plans/ payments/ audit/     <section>_page.dart لكل قسم
    restaurants/                أكبر قسم، متقسم:
      restaurants_page.dart     القائمة والكروت والتفاصيل
      restaurants_data.dart     حزمة البيانات المشتركة (RestaurantsData)
      restaurant_form.dart      نموذج إضافة/تعديل مطعم
      subscription_form.dart    نموذج الاشتراك
      hours_form.dart           نموذج مواعيد العمل
tool/build_web.sh               بناء الويب وتحديث dist/
```

## قواعد التوسعة

- قسم جديد = مجلد جديد في `lib/features/` فيه `<name>_page.dart`، ويتسجل في `features/shell/shell.dart`.
- أي كود مشترك بين الأقسام يروح `lib/core/` مش يتكرر.
- كل نداء باك إند عن طريق `core/api.dart` (Api.i) — ممنوع http مباشر.
- مفيش بيانات ثابتة: كل حاجة من الـ API.

## البناء والنشر

```
flutter pub get
flutter analyze        # لازم 0 errors
bash tool/build_web.sh # يبني ويحدث dist/ (dist متسجل في الريبو)
```

النشر تلقائي على Vercel (dist/ كملفات ثابتة) مع كل push على main.
