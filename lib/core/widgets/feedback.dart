import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../network/api.dart';
import '../theme/app_colors.dart';
import '../constants/app_strings.dart';
import '../theme/app_text.dart';
import '../theme/app_spacing.dart';
import 'loader.dart';

OverlayEntry? _toastEntry;

/// Message bar drawn in the root overlay, so it is visible above dialogs too.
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
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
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

/// Shows a dialog and, when the user presses save with invalid data, keeps
/// the user's input: it shows [check]'s message and reopens the dialog.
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

String errText(Object e) => e is ApiException ? e.message : kUnexpectedError;

/// الإطار الموحّد لكل نوافذ النظام: عنوان، محتوى بعرض من [AppSizes]، وصف الأزرار.
/// الشكل قبل/بعد واحد بالبكسل: نفس [AlertDialog] ونفس الترتيب، بس مكتوب مرة واحدة.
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
    this.cancelLabel = kAuditActionCancel,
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

Future<bool> confirmDialog(BuildContext c, String msg, {String ok = kConfirm, String? title}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text(kAuditActionCancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
      ],
    ),
  );
  return r == true;
}

Future<void> copyText(BuildContext c, String t) async {
  await Clipboard.setData(ClipboardData(text: t));
  if (c.mounted) toast(c, kCopied);
}

