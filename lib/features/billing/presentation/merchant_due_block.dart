import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';
import '../domain/merchant_due.dart';

/// مكوّنات المستحقات من `merchant_due` (schema=v2): من مبيعات الأكل ناقص
/// المستقطعات للصافي. `ads_credit_due` بيتعرض جوّه المستقطعات — v1 ما كانش
/// بيرجّعه، فالصافي كان بيطلع أكبر من الحقيقة بـ٨٠ على المتجر #11.
class MerchantDueBlock extends StatelessWidget {
  final MerchantDue? due;
  const MerchantDueBlock(this.due, {super.key});

  static const _caseLabels = <String, String>{
    'partner_cash': kMerchantDueCasePartnerCash,
    'regular_cash': kMerchantDueCaseRegularCash,
    'regular_electronic': kMerchantDueCaseRegularElectronic,
    'unspecified': kMerchantDueCaseUnspecified,
  };

  Widget _line(String label, num value, {bool strong = false, String? note}) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style: TextStyle(fontWeight: strong ? FontWeight.w800 : FontWeight.w600)),
        subtitle: note == null ? null : Text(note, style: const TextStyle(fontSize: AppText.sizeXxs)),
        trailing: Text(
          money(value),
          style: TextStyle(
            fontWeight: strong ? FontWeight.w800 : FontWeight.bold,
            color: value < 0 ? kDanger : null,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final d = due;
    if (d == null) {
      // مفيش fallback صامت لأرقام v1 — دي بالظبط اللي كانت بتطلع غلط.
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(kMerchantDueMissing, style: const TextStyle(color: kDanger, fontSize: AppText.sizeXs, height: 1.5)),
      );
    }
    final cases = d.cases.entries.where((e) => (e.value['orders'] ?? 0) > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(kMerchantDueTitle, kMerchantDueTip),
        _line(kMerchantDueFoodOwed, d.foodOwed),
        _line(kMerchantDueDeductions, -d.deductions,
            note: (-d.deductions) > 0 ? kMerchantDueDeductionsCreditNote : null),
        if (d.adsCreditDue != 0) _line(kMerchantDueAdsCredit, d.adsCreditDue, note: kMerchantDueInsideDeductions),
        if (d.cancelTripDue != 0) _line(kMerchantDueCancelTrip, -d.cancelTripDue, note: kMerchantDueInsideDeductions),
        if (d.cancelPenaltyDue != 0) _line(kMerchantDueCancelPenalty, -d.cancelPenaltyDue, note: kMerchantDueInsideDeductions),
        if (d.refundFoodDue != 0) _line(kMerchantDueRefundFood, d.refundFoodDue, note: kMerchantDueInsideDeductions),
        const Divider(),
        _line(kMerchantDueNet, d.netToMerchant, strong: true),
        if (!d.reconciles)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(kMerchantDueMismatch,
                style: const TextStyle(color: kDanger, fontSize: AppText.sizeXs, fontWeight: FontWeight.w700)),
          ),
        if (d.paymentsTotal != 0) _line(kMerchantDuePayments, d.paymentsTotal),
        if (d.carriedTotal != 0) _line(kMerchantDueCarried, d.carriedTotal),
        _line(kMerchantDueNetAfterPayments, d.netAfterPayments, strong: true),
        // عدد الطلبات مش مبلغ: بيتكتب رقم من غير «ج.م».
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text(kMerchantDueOrders, style: TextStyle(fontWeight: FontWeight.w600)),
          trailing: Text('${d.ordersCounted}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        if (cases.isNotEmpty) ...[
          const SectionTitle(kMerchantDueCases, kMerchantDueCasesNote),
          for (final c in cases)
            _line(
              _caseLabels[c.key] ?? c.key,
              c.value['net_to_merchant'] ?? 0,
              // العدد في آخر السطر بلافته: الرقم لوحده وسط بنود مبالغ بيتلخبط.
              note: '$kMerchantDueCaseFood ${money(c.value['food'] ?? 0)}'
                  ' • $kMerchantDueCaseCommission ${money(c.value['commission'] ?? 0)}'
                  ' • $kMerchantDueCaseGateway ${money(c.value['gateway'] ?? 0)}'
                  ' • $kMerchantDueCaseAdjustment ${money(c.value['adjustment'] ?? 0)}'
                  ' • $kMerchantDueOrdersCount ${(c.value['orders'] ?? 0).toInt()}',
            ),
        ],
        if (d.otherChargesTotal != 0) _line(kMerchantDueOther, d.otherChargesTotal, note: kMerchantDueOtherNote),
      ],
    );
  }
}
