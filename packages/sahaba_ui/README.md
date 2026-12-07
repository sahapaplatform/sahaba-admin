# sahaba_ui

الودجت المشتركة بين لوحة الأدمن (`sahaba-admin`) ولوحة التاجر (`sahaba-management`).

- **مالهاش نسخة محلية في أي تطبيق.** أي تعديل هنا = تاج جديد + bump في التطبيقين.
- **مفيش نصوص جوه الباكدج.** كل نص بيتعرض بيتتمرر من التطبيق.
- **مفيش أي حاجة تخص الفلوس.**

## الاستخدام

```yaml
sahaba_ui:
  git:
    url: https://github.com/sahapaplatform/sahaba-ui.git
    ref: v0.1.0
```

## اللي جوه

- **v0.1.0:** `AppColors` · `AppSpacing/AppRadius/AppSizes` · `AppText` · `AppIcons` · `responsive` (Breakpoints, ContentColumn, ResponsiveGrid, pagePadding) · `SearchBox` · `browser` abstraction.
- **v0.2.0:** `AppSpinner` · `AppLoader` (تحميل/خطأ/إعادة محاولة) · `FormDialog` (نافذة النظام الموحّدة + حالة busy) · `toast` · `confirmDialog` · `showDialogChecked` · `copyText`.
  كل النصوص باراميترات: `loadingLabel`, `retryLabel`, `errorText`, `cancelLabel`, `confirmLabel`, `ok`, `cancel`, `copiedLabel`.
