import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import 'loader.dart';

OverlayEntry? _toastEntry;

/// شريط رسالة فوق كل حاجة (بيبان فوق النوافذ كمان).
void toast(BuildContext c, String m, {bool error = false}) {
  final overlay = Overlay.maybeOf(c, rootOverlay: true);
  if (overlay == null) return;
  _toastEntry?.remove();
  final w = math.min(420.0, MediaQuery.of(c).size.width - 32);
  late final OverlayEntry e;
  e = OverlayEntry(
    builder: (ctx) => Positioned(
      left: 0,
      right: 0,
      bottom: 24 + MediaQuery.of(ctx).viewInsets.bottom,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: error ? kDanger : kInk,
            borderRadius: BorderRadius.circular(AppRadius.md),
            elevation: 6,
            child: Container(
              width: w,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Text(m, style: const TextStyle(color: kWhite, fontSize: AppText.sizeMd)),
            ),
          ),
        ),
      ),
    ),
  );
  _toastEntry = e;
  overlay.insert(e);
  Future.delayed(const Duration(milliseconds: 3500), () {
    if (_toastEntry == e) _toastEntry = null;
    if (e.mounted) e.remove();
  });
}

/// بيفتح نافذة، ولو المستخدم دوس حفظ والبيانات ناقصة بيرجّع رسالة [check]
/// ويفتح النافذة تاني من غير ما يضيّع اللي المستخدم كتبه.
Future<bool?> showDialogChecked(String? Function() check,
    {required BuildContext context, required WidgetBuilder builder}) async {
  while (true) {
    final ok = await showDialog<bool>(context: context, builder: builder);
    if (ok != true) return ok;
    final err = check();
    if (err == null) return true;
    if (context.mounted) toast(context, err, error: true);
  }
}

/// الإطار الموحّد لكل نوافذ النظام: عنوان، محتوى بعرض من [AppSizes]، وصف الأزرار.
/// الشكل قبل/بعد واحد بالبكسل: نفس [AlertDialog] ونفس الترتيب، بس مكتوب مرة واحدة.
///
/// النصوص بتتمرر: `cancelLabel` و`confirmLabel` بـnull معناهم مفيش زرار.
class FormDialog extends StatelessWidget {
  final String title;
  final Widget? titleWidget; // عنوان مركّب (Row مثلًا) بدل النص العادي
  final Widget child;
  final double? width; // عرض المحتوى، من AppSizes.dialog*
  final double? height;
  final bool scroll; // لفّ المحتوى في SingleChildScrollView
  final String? cancelLabel; // null = مفيش زرار إلغاء
  final VoidCallback? onCancel; // الافتراضي: إغلاق بـfalse
  final String? confirmLabel; // null = مفيش زرار تأكيد
  final VoidCallback? onConfirm; // الافتراضي: إغلاق بـtrue
  final bool busy;
  final String? busyLabel; // نص جانب السبينر وقت الشغل. الافتراضي: نفس نص التأكيد
  const FormDialog({
    super.key,
    this.title = '',
    this.titleWidget,
    required this.child,
    this.width,
    this.height,
    this.scroll = false, // الافتراضي: المحتوى زى ما هو. اللف بيطلب صريح.
    this.cancelLabel,
    this.onCancel,
    this.confirmLabel,
    this.onConfirm,
    this.busy = false,
    this.busyLabel,
  });

  @override
  Widget build(BuildContext context) {
    Widget body = child;
    if (scroll) body = SingleChildScrollView(child: body);
    if (width != null || height != null) body = SizedBox(width: width, height: height, child: body);
    return AlertDialog(
      title: titleWidget ?? Text(title),
      content: body,
      actions: [
        if (cancelLabel != null)
          TextButton(
              onPressed: onCancel ?? () => Navigator.pop(context, false), child: Text(cancelLabel!)),
        if (confirmLabel != null)
          FilledButton(
            onPressed: busy ? null : (onConfirm ?? () => Navigator.pop(context, true)),
            child: busy
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    const AppSpinner(size: AppSizes.spinnerMd),
                    AppSpacing.hGapSm,
                    Text(busyLabel ?? confirmLabel!),
                  ])
                : Text(confirmLabel!),
          ),
      ],
    );
  }
}

/// تأكيد سريع: رسالة + زرارين. نصوص الأزرار بتتمرر من التطبيق.
Future<bool> confirmDialog(
  BuildContext c,
  String msg, {
  required String ok,
  required String cancel,
  String? title,
}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
      ],
    ),
  );
  return r == true;
}

/// ينسخ نص ويقول للمستخدم إنه اتنسخ. [copiedLabel] من التطبيق.
Future<void> copyText(BuildContext c, String t, {required String copiedLabel}) async {
  await Clipboard.setData(ClipboardData(text: t));
  if (c.mounted) toast(c, copiedLabel);
}
