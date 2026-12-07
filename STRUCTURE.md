# هيكل كود لوحة الأدمن

الهيكل ده اتعمل من غير أى تغيير فى الشكل أو السلوك: نفس الشاشات، نفس النصوص، نفس التدفقات.

## الشجرة

```
lib/
  main.dart                 نقطة التشغيل
  app/
    app.dart                MaterialApp + الثيم + الراوتر
    routes.dart             كل مسارات التطبيق (AppRoute) فى مكان واحد
    theme.dart              buildTheme + AppScrollBehavior
  core/
    config/config.dart      مفاتيح المشروع (Supabase …)
    network/
      api.dart              عميل الـAPI (token, refresh, CRUD)
      api_exception.dart    ApiException لوحده
    models/                 موديلات الـAPI + fromJson/toJson
      auth_session.dart, restaurant.dart, order.dart, courier.dart, plan.dart, models.dart
    constants/
      app_strings.dart      كل النصوص العربية/الإنجليزية (١١٠٠+ ثابت)
      api_errors.dart       خريطة رسائل الأخطاء
    theme/app_colors.dart   كل الألوان (ممنوع Color(0x..) جوه الشاشات)
    utils/                  format.dart, compress.dart
    widgets/                المكونات المشتركة — كل ويدجت فى ملفه
      status_chip, page_header, res_tile, loader, pull_to_refresh, search_box,
      restaurant_picker, stat_card, d_section, layout, store_search, info_tip,
      pending_image, forms, feedback, badge_style_controls, map_pin_picker
      common_widgets.dart   barrel: export لكل اللى فوق (الـimports القديمة شغالة زى ما هى)
    core.dart               barrel عام: colors + strings + format + widgets + models + api
  features/<الميزة>/
    data/                   نداءات الـAPI الخاصة بالميزة
    domain/                 بيانات/منطق الميزة
    presentation/           الشاشات والدايلوجات
```

## القواعد

1. **كل شاشة فى ملفها.** اسم الملف snake_case واسم الكلاس PascalCase (`orders_page.dart` → `OrdersPage`).
2. **كل ويدجت مشترك فى ملفه جوه `core/widgets/`**، وبيتضاف لـ`common_widgets.dart` (export) عشان كل الشاشات تشوفه من نفس المكان.
3. **أى دايلوج أو بوكس كبير يطلع فى ملفه** جوه `presentation/` (مثال: `order_dialog.dart`, `courier_box.dart`, `billing_statement.dart`).
4. **ممنوع نص عربى جوه شاشة.** أى نص جديد يتضاف ثابت فى `app_strings.dart` باسم `k...` ويُستخدم منه.
5. **ممنوع لون جوه شاشة.** أى لون جديد يتضاف فى `app_colors.dart`.
6. **الملفات الكبيرة** (restaurants, menu, food_categories, store_types, restaurant_form) مقسومة بـ`part`/`part of` — ملفات الـpart مفيهاش `import`؛ الـimports فى المكتبة الأم.
7. **الموديلات فى `core/models/`**: الـ`fromJson` بيقرأ الردود. الشاشات لسه على الـmaps لحد ما تتحول فى مرحلة تانية.

## إزاى تضيف ميزة جديدة من غير ما تكسر حاجة

1. اعمل فولدر `lib/features/<اسم الميزة>/presentation/`.
2. الشاشة ملف واحد `xxx_page.dart` + أى دايلوج فى ملفه.
3. النصوص فى `app_strings.dart` (قسم جديد فى الآخر)، والألوان فى `app_colors.dart`.
4. لو محتاج ويدجت جديد يستخدم فى أكتر من شاشة: `core/widgets/<اسم>.dart` + export فى `common_widgets.dart`.
5. المسار فى `app/routes.dart`، واللينك فى الـshell.
6. النداءات فى `data/`، والموديل فى `core/models/` لو الرد ليه شكل ثابت.

## التحقق

- `flutter analyze` + `flutter test` على كل PR (CI).
- أى فرع غير `main` بينشر على قناة معاينة: `sahaba-admin-app--preview-verify-<hash>.web.app`.
