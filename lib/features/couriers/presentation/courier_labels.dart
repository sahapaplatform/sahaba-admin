import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

/// أسماء أنواع حركات العهدة والصناديق بالعربي (مصدر واحد لكل شاشات المناديب).
const kEntryTypeAr = <String, String>{
  'paid_to_store': kPaidStoreOnPickup,
  'collected_food': kCollectFoodCash,
  'collected_fees': kCollectDeliveryAndService,
  'courier_pay': kNavCourierPay,
  'store_refund': kStoreRefundedFood,
  'float': kOpeningCustodyPaid,
  'settlement_received': kReceivedInSettlement,
  'settlement_paid': kPaidInSettlement,
  'adjustment': kCorrection,
};

const kBucketAr = <String, String>{
  'order_money': kFoodCashBox,
  'sahaba_fee': kSahabaFeesBox,
  'courier_pay': kNavCourierPay,
};

/// الرصيد الصافي بجملة مفهومة: موجب = معاه فلوس لسحابة، سالب = سحابة مدينة له.
String netLabel(dynamic net) {
  final n = numOf(net);
  if (n == 0) return kSettled;
  return n > 0 ? 'معاه لسحابة ${money(n)}' : 'سحابة مدينة له ${money(-n)}';
}

Color netColor(dynamic net) {
  final n = numOf(net);
  if (n == 0) return kInkMuted;
  return n > 0 ? kAmberInk : kSuccessText;
}

/// ٣ صناديق جنب بعض (فلوس الأكل / رسوم سحابة / أجر المندوب) + الصافي.
class BalanceBoxes extends StatelessWidget {
  final Map<String, dynamic> b;
  const BalanceBoxes(this.b, {super.key});

  Widget _box(String label, dynamic v, String tip) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    decoration: BoxDecoration(
      color: kFill,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
            ),
            infoTip(tip),
          ],
        ),
        Text(
          money(v),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppText.sizeMd),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _box(kFoodCashBox, b['order_money'], kCustodyIntroTip),
        _box(kSahabaFeesBox, b['sahaba_fee'], kDeliveryServiceCollectedTip),
        _box(kNavCourierPay, b['courier_pay'], kSahabaOwesTip),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: netColor(b['net']).withValues(alpha: .12),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Text(
            netLabel(b['net']),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: netColor(b['net']),
            ),
          ),
        ),
      ],
    );
  }
}
