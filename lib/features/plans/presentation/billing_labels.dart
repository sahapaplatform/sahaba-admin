import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// Arabic names and plain-language explanations for plan billing types and ledger entry kinds.
/// Shared by the plans screen, the subscription dialog and the billing screens.
const kBillingTypes = <String, String>{
  'flat_monthly': kPlanTypeFixed,
  'percent': kPlanTypePercent,
  'percent_plus_fixed': kPlanTypePercentPlusFixed,
  'flat_plus_percent': kPlanTypeSubPlusPercent,
};

const kBillingTypeHelp = <String, String>{
  'flat_monthly': kPlanTypeFixedTip,
  'percent': kPlanTypePercentTip,
  'percent_plus_fixed': kPlanTypePercentPlusFixedTip,
  'flat_plus_percent': kPlanTypeSubPlusPercentTip,
};

const kEntryKinds = <String, String>{
  'commission': kPlanPercentPerOrder,
  'fixed_fee': kLedgerFixedFee,
  'over_cap_fee': kLedgerOverCapFee,
  'subscription_fee': kLedgerSubscriptionFee,
  'min_topup': kMinMonthlyTopUp,
  'adjustment': kManualAdjustment,
  'settlement': kSettlementReceiveCash,
  'platform_discount': kLedgerSahabaDiscount,
  'delivery_fee': kLedgerDeliveryFee,
  'food_credit': kLedgerFoodCredit,
  'payment_fee': kLedgerGatewayFee,
};

const kEntryKindHelp = <String, String>{
  'commission': kPlanPercentBaseTip,
  'fixed_fee': kPlanFixedPerOrderTip,
  'over_cap_fee': kPlanOverCapFeeTip,
  'subscription_fee': kPlanPriceForDurationTip,
  'min_topup': kPlanMinMonthlyTopUpTip,
  'adjustment': kManualAdjustmentEntryTip,
  'settlement': kLedgerCashReceivedTip,
  'payment_fee': kPlanGatewayFeeNote,
  'platform_discount': kLedgerSahabaDiscountTip,
  'delivery_fee': kPlanDeliveryByCourierTip,
  'food_credit': kLedgerFoodCreditTip,
};

String planTerms(Map<String, dynamic> p) {
  final t = '${p['billing_type']}';
  final parts = <String>[];
  final annual = numOf(p['annual_discount_percent']);
  final term = numOf(p['default_term_months']);
  final monthly = numOf(p['monthly_price'] ?? p['monthly_price_snapshot']);
  if (t == 'flat_monthly' || t == 'flat_plus_percent') {
    parts.add('${money(monthly)} / شهر');
    // An annual plan must not read like its monthly twin: show the year total, the saving and the monthly equivalent.
    if (annual > 0 && term >= 12 && monthly > 0) {
      final year = monthly * term * (1 - annual / 100);
      parts.add('${money(year.round())} / سنة (خصم $annual% بدل ${money(monthly * term)})');
      parts.add('${money((year / term).round())} / شهر مكافئ');
    }
  }
  if (t != 'flat_monthly' && numOf(p['commission_percent']) > 0) parts.add('${numOf(p['commission_percent'])}% من كل طلب');
  if (t == 'percent_plus_fixed' && numOf(p['fixed_fee_per_order']) > 0) parts.add('+ ${money(p['fixed_fee_per_order'])} على الطلب');
  if (numOf(p['min_monthly_fee']) > 0) parts.add('حد أدنى ${money(p['min_monthly_fee'])} شهريا');
  if (p['monthly_order_cap'] != null) {
    final fee = numOf(p['over_cap_fee']);
    parts.add(p['over_cap_behavior'] == 'per_order_fee' && fee > 0
        ? 'سقف ${p['monthly_order_cap']} طلب (بعدها ${money(fee)} للطلب)'
        : p['over_cap_behavior'] == 'per_order_fee'
            ? 'سقف ${p['monthly_order_cap']} طلب في الشهر (التجربة — بعدها تنقل لباقة مدفوعة)'
            : 'سقف ${p['monthly_order_cap']} طلب في الشهر');
  }
  return parts.isEmpty ? kNoNumbersYet : parts.join(' • ');
}

/// Small grey explanation line used under fields and section titles.
class HelpText extends StatelessWidget {
  final String text;
  const HelpText(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.sm),
        child: Text(text, style: const TextStyle(color: kInkSoft, fontSize: AppText.sizeXs, height: 1.5)),
      );
}

/// Section title with a one-line description of what the section controls.
class SectionTitle extends StatelessWidget {
  final String title;
  final String help;
  const SectionTitle(this.title, this.help, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: kBrand, fontSize: AppText.sizeLg)),
          HelpText(help),
          const Divider(height: 8),
        ]),
      );
}
