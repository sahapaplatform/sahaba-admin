import 'package:material_ui/material_ui.dart';
import 'package:sahaba_ui/sahaba_ui.dart' as ui;

import '../network/api.dart';
import '../constants/app_strings.dart';

/// نصوص الأدمن للنوافذ المشتركة — الباكدج بياخدها باراميتر عشان يفضل بلا نصوص.
String errText(Object e) => e is ApiException ? e.message : kUnexpectedError;

/// شريط الرسالة: الودجت في الباكدج، والنداء هنا بنفس الاسم القديم.
void toast(BuildContext c, String m, {bool error = false}) =>
    ui.toast(c, m, error: error);

/// فتح نافذة مع تحقق: لو [check] رجّع رسالة، النافذة تفتح تاني والمستخدم
/// مايضيّعش اللي كتبه.
Future<bool?> showDialogChecked(String? Function() check,
        {required BuildContext context, required WidgetBuilder builder}) =>
    ui.showDialogChecked(check, context: context, builder: builder);

/// الإطار الموحّد لكل نوافذ الأدمن — نصوص الأزرار الافتراضية من app_strings.
class FormDialog extends StatelessWidget {
  final String title;
  final Widget? titleWidget;
  final Widget child;
  final double? width;
  final double? height;
  final bool scroll;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final String? confirmLabel;
  final VoidCallback? onConfirm;
  final bool busy;
  final String? busyLabel;
  const FormDialog({
    super.key,
    this.title = '',
    this.titleWidget,
    required this.child,
    this.width,
    this.height,
    this.scroll = false,
    this.cancelLabel = kAuditActionCancel,
    this.onCancel,
    this.confirmLabel,
    this.onConfirm,
    this.busy = false,
    this.busyLabel,
  });

  @override
  Widget build(BuildContext context) => ui.FormDialog(
        title: title,
        titleWidget: titleWidget,
        width: width,
        height: height,
        scroll: scroll,
        cancelLabel: cancelLabel,
        onCancel: onCancel,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        busy: busy,
        busyLabel: busyLabel,
        child: child,
      );
}

Future<bool> confirmDialog(BuildContext c, String msg, {String ok = kConfirm, String? title}) =>
    ui.confirmDialog(c, msg, ok: ok, cancel: kAuditActionCancel, title: title);

Future<void> copyText(BuildContext c, String t) =>
    ui.copyText(c, t, copiedLabel: kCopied);
