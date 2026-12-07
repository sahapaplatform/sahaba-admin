import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

/// حوار تأكيد التحصيل. بيرجّع المبلغ والمرجع والتاريخ، أو null لو اتلغى.
/// شاشة الإعلانات وكارت طلب الإعلان بيستخدموا نفس الحوار عشان المسار يفضل واحد.
Future<({num amount, String ref, String? paidOn})?> promptFunding(
  BuildContext context, {
  required num total,
  required num remaining,
}) async {
  final amount = TextEditingController(
    text: (remaining > 0 ? remaining : total).toStringAsFixed(0),
  );
  final ref = TextEditingController();
  final paidOn = TextEditingController();
  String? err;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => FormDialog(
title: kConfirmCollection,
cancelLabel: kAuditActionCancel,
confirmLabel: kConfirm,
onConfirm: () {
              if (ref.text.trim().isEmpty) {
                setLocal(() => err = kReferenceRequiredTip);
                return;
              }
              if (num.tryParse(amount.text.trim()) == null) {
                setLocal(() => err = kAmountInvalid);
                return;
              }
              Navigator.pop(ctx, true);
            },
child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text('إجمالى الحملة: ${moneyOf(total)}'),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text('المتبقى قبل القيد: ${moneyOf(remaining)}'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: kCollectedAmount),
            ),
            TextField(
              controller: ref,
              decoration: const InputDecoration(
                labelText: kReferenceRequired,
              ),
            ),
            TextField(
              controller: paidOn,
              decoration: const InputDecoration(
                labelText: kCollectionDateHint,
              ),
            ),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(err!, style: const TextStyle(color: kDanger)),
              ),
          ],
        )),
    ),
  );
  if (ok != true) return null;
  return (
    amount: num.parse(amount.text.trim()),
    ref: ref.text.trim(),
    paidOn: paidOn.text.trim().isEmpty ? null : paidOn.text.trim(),
  );
}

/// نص المبلغ بنفس شكل شاشة الإعلانات (من غير كسور).
// نفس تنسيق الفلوس في كل اللوحة — مش تقريب لجنيه صحيح.
String moneyOf(num v) => money(v);
