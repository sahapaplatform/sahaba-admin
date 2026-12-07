import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import 'fund_prompt.dart';

/// كارت طلب إعلان جوه «طلبات محتاجة تدخل»: نفس شكل باقى كروت الشاشة.
/// الملاحظة («ملاحظة للمنصة») بتتعرض لما تيجى من السيرفر، والسطر بيختفى
/// خالص لو الحقل مش موجود — العمود لسه مش منشور على الإنتاج.
class AdsRequestCard extends StatelessWidget {
  final Map<String, dynamic> campaign;
  final bool busy;

  /// الموافقة = مسار التحصيل الموجود (بيفتح حوار المبلغ والمرجع).
  final VoidCallback? onApprove;

  /// الرفض بيتنادى من الشاشة بعد التأكيد.
  final VoidCallback? onReject;

  /// فتح الحملة فى شاشة الإعلانات.
  final VoidCallback? onOpen;

  const AdsRequestCard({
    super.key,
    required this.campaign,
    this.busy = false,
    this.onApprove,
    this.onReject,
    this.onOpen,
  });

  /// أى اسم للحقل بييجى من السيرفر بيتمسك؛ مش موجود = مفيش سطر.
  String? get _note {
    for (final k in const ['note', 'merchant_note', 'request_note']) {
      final v = campaign[k];
      if (v != null && '$v'.trim().isNotEmpty) return '$v'.trim();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final name = '${campaign['restaurant_name'] ?? kNoStoreName}';
    final cat = campaign['category_id'] == null
        ? kAllCategories
        : '${campaign['category_name'] ?? kAllCategories}';
    final days = campaign['days_purchased'] ?? campaign['days'] ?? 0;
    final total = numOf(campaign['total_amount']);
    final note = _note;
    final sentAt = campaign['created_at'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'طلب إعلان  •  $name',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: AppText.sizeLg,
                    ),
                  ),
                ),
                Chip(label: const Text(kAwaitingCollection)),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('$cat   •   $days $kAdsRequestDays   •   ${moneyOf(total)}'),
            if (sentAt != null)
              Text(
                '$kAdsRequestSent: ${dt(sentAt)}',
                style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
              ),
            if (note != null) Text('$kAdsRequestNote: $note'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton(
                  onPressed: busy ? null : onApprove,
                  child: const Text(kAdsRequestApprove),
                ),
                OutlinedButton(
                  onPressed: busy ? null : onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kDanger,
                  ),
                  child: const Text(kAdsRequestReject),
                ),
                TextButton(
                  onPressed: busy ? null : onOpen,
                  child: const Text(kAdsRequestOpen),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
