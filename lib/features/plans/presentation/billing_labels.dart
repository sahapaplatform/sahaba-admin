import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// Arabic names and plain-language explanations for plan billing types and ledger entry kinds.
/// Shared by the plans screen, the subscription dialog and the billing screens.
const kBillingTypes = <String, String>{
  'flat_monthly': 'اشتراك شهري ثابت',
  'percent': 'نسبة من المبيعات',
  'percent_plus_fixed': 'نسبة + مبلغ ثابت على كل طلب',
  'flat_plus_percent': 'اشتراك شهري + نسبة',
};

const kBillingTypeHelp = <String, String>{
  'flat_monthly': 'المتجر بيدفع مبلغ ثابت كل شهر مهما كان عدد طلباته. المبلغ بيتسجل في كشف حسابه أول ما الاشتراك يبدأ أو يتجدد.',
  'percent': 'مفيش اشتراك شهري. بتاخد نسبة من سعر الأكل في كل طلب يتسلّم. النسبة بتتحسب من سعر الأكل بعد الخصم والكوبون، من غير التوصيل ورسوم الخدمة.',
  'percent_plus_fixed': 'مفيش اشتراك شهري. على كل طلب يتسلّم بتاخد نسبة من سعر الأكل + مبلغ ثابت (مثلا 3% + 2 جنيه).',
  'flat_plus_percent': 'اشتراك شهري صغير + نسبة أقل من كل طلب يتسلّم. الاتنين بيتسجلوا في كشف الحساب.',
};

const kEntryKinds = <String, String>{
  'commission': 'نسبة من طلب',
  'fixed_fee': 'رسم ثابت على طلب',
  'over_cap_fee': 'رسم طلب فوق السقف',
  'subscription_fee': 'رسوم اشتراك',
  'min_topup': 'تكملة الحد الأدنى',
  'adjustment': 'تعديل يدوي',
  'settlement': 'تسوية (استلام فلوس)',
  'platform_discount': 'خصم ممول من سحابة',
  'delivery_fee': 'رسوم توصيل سحابة',
  'food_credit': 'فلوس أكل للمتجر عند سحابة',
  'payment_fee': 'رسوم بوابة دفع على طلب إلكتروني',
};

const kEntryKindHelp = <String, String>{
  'commission': 'نسبة الباقة من سعر الأكل بعد خصومات المطعم والكوبون. خصومات سحابة مبتحسبش على المطعم: بترجعله كاملة.',
  'fixed_fee': 'المبلغ الثابت لكل طلب في باقة النسبة + مبلغ ثابت.',
  'over_cap_fee': 'رسم على الطلبات اللي عدّت سقف الشهر في الباقات اللي سقفها بالرسم.',
  'subscription_fee': 'سعر الاشتراك عن المدة (بعد خصم السنة لو فيه).',
  'min_topup': 'الفرق اللي اتضاف عشان المتجر يوصل للحد الأدنى الشهري.',
  'adjustment': 'تعديل كتبته بنفسك (زيادة أو خصم) مع سبب.',
  'settlement': 'فلوس استلمتها من المتجر، بتنقص المستحق.',
  'payment_fee': 'نسبة + مبلغ ثابت بيتسجلوا على المتجر لكل طلب فيزا/محفظة يتسلّم، من نفس أساس العمولة. النسب بتتعيّن لكل متجر من فورمه (قسم التوصيل والفلوس).',
  'platform_discount': 'خصم على الطلب دفعته سحابة للعميل. بيرجع للمطعم بالكامل، فبيظهر بالسالب وبيقلل المستحق عليه.',
  'delivery_fee': 'الطلب اتوصّل بمندوب سحابة: في الكاش: قبض من العميل ثمن الأكل + التوصيل ودفع للمتجر ثمن الأكل عند الاستلام. في الأونلاين مدفعش ولا قبض حاجة. الرسوم دي بتاعت سحابة فمبيتسجلش على المتجر حاجة (القيمة 0).',
  'food_credit': 'سحابة قبضت ثمن الأكل من العميل: إما متجر شريك (المندوب قبض ومدفعش للمتجر حاجة) أو طلب اتدفع أونلاين (فيزا/محفظة). لو المتجر هو اللي وصّل بيتضاف رسم التوصيل كمان. المبلغ بيتجمع للمتجر عند سحابة ويتحوله آخر الشهر، فبيظهر بالسالب.',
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
  return parts.isEmpty ? 'لسه من غير أرقام' : parts.join(' • ');
}

/// Small grey explanation line used under fields and section titles.
class HelpText extends StatelessWidget {
  final String text;
  const HelpText(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 6),
        child: Text(text, style: const TextStyle(color: Colors.black54, fontSize: 12, height: 1.5)),
      );
}

/// Section title with a one-line description of what the section controls.
class SectionTitle extends StatelessWidget {
  final String title;
  final String help;
  const SectionTitle(this.title, this.help, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: kBrand, fontSize: 15)),
          HelpText(help),
          const Divider(height: 8),
        ]),
      );
}
