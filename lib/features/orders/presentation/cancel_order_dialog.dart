import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import 'cancel_reason.dart';

/// حوار إلغاء الطلب: السبب إجبارى (مين اللي غلط) قبل ما الزرار يشتغل.
/// السيرفر بيرفض الاسترداد من غير سبب (`REFUND_REASON_REQUIRED`)، والقاعدة إن
/// اللي غلط يتحمله — فالحوار مش بيسمح بالإلغاء من غير ما تقول مين.
/// بيرجع نص السبب اللي هيتبعت للسيرفر، أو null لو المستخدم قفل.
Future<String?> showCancelOrderDialog(BuildContext context) async {
  final note = TextEditingController();
  String? who;
  String? err;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setLocal) => FormDialog(
        title: kCancelOrder,
        cancelLabel: kBack,
        confirmLabel: kCancelOrder,
        onConfirm: () {
          if (who == null) {
            setLocal(() => err = kCancelReasonRequired);
            return;
          }
          Navigator.pop(c, true);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: who,
              isExpanded: true,
              decoration: const InputDecoration(labelText: kCancelReason),
              items: [
                for (final e in cancelReasons.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setLocal(() {
                who = v;
                err = null;
              }),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: kCancelReasonNote),
            ),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(err!, style: const TextStyle(color: kDanger)),
              ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                kCancelNoRefundNote,
                style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (ok != true) return null;
  return cancelReasonText(who, note.text);
}
