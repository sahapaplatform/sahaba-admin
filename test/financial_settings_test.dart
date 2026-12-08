import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/financial_settings/domain/financial_settings.dart';

/// الشاشة دي قراءة بس: القيم بتتنسّق بـmoney()، وكل صف بيقول مفتاحه ومين بيملكه،
/// والمفتاح اللي مفيش شاشة بتحرره بيتقال عليه صريح.
void main() {
  final vals = <String, String>{
    'fees.customer_pct': '2',
    'fees.customer_fixed': '3',
    'fees.gateway_pct': '3',
    'fees.gateway_fixed': '3',
    'tax.default_pct': '0',
    'ads.daily_price': '15',
    'ads.all_daily_price': '40',
    'ads.min_days': '3',
    'ads.block_title': 'مطاعم مميزة',
    'customer_delivery_max_km': '15',
    'customer_delivery:default': '{"base":15,"per_km":3}',
    'customer_delivery:1': '{"base":10,"per_km":3}',
    'courier_pay_max_km': '15',
    'courier_pay_missing_km': '3',
    'courier_pay:default': '{"pickup_fee":5,"per_km_pickup":2,"per_km_delivery":2,"delivery_fee":18,"order_fee":7}',
    'merchant_debt_cap': '500',
    'subscription_grace_days': '7',
  };
  final govs = <Map<String, dynamic>>[
    {'id': 1, 'name_ar': 'القاهرة'},
    {'id': 2, 'name_ar': 'الجيزة'},
  ];

  FinRow rowOf(FinancialSettingsSnapshot s, String key) =>
      s.sections.expand((x) => x.rows).firstWhere((r) => r.key == key);

  test('كل رقم بيتنسّق بـmoney() وبيقول مفتاحه', () {
    final s = buildFinancialSettings(vals, govs);
    expect(rowOf(s, 'fees.customer_fixed').value, '3 ج.م');
    expect(rowOf(s, 'fees.customer_pct').value, '2%');
    expect(rowOf(s, 'ads.all_daily_price').value, '40 ج.م');
    expect(rowOf(s, 'ads.min_days').value, '3 يوم');
    expect(rowOf(s, 'subscription_grace_days').value, '7 يوم');
    expect(rowOf(s, 'customer_delivery_max_km').value, '15 كم');
  });

  test('المفتاح اللي مفيش شاشة بتحرره بيتقال عليه صريح ومفيش له زرار تعديل', () {
    final s = buildFinancialSettings(vals, govs);
    for (final k in ['ads.daily_price', 'ads.min_days', 'ads.block_title']) {
      final r = rowOf(s, k);
      expect(r.ownerPath, isNull, reason: k);
      expect(r.note, kFinEditedHere, reason: k);
    }
    for (final k in ['courier_pay_max_km', 'courier_pay_missing_km']) {
      final r = rowOf(s, k);
      expect(r.ownerPath, isNull, reason: k);
      expect(r.note, kFinEditedHere, reason: k);
    }
    expect(rowOf(s, 'ads.all_daily_price').ownerPath, 'ads-prices');
    expect(rowOf(s, 'fees.customer_pct').ownerPath, 'settings');
  });

  test('محافظة من غير مفتاح خاص بتظهر بالقيمة الافتراضية ومكتوب إنها وراثة', () {
    final s = buildFinancialSettings(vals, govs);
    final cairo = rowOf(s, 'customer_delivery:1');
    final giza = rowOf(s, 'customer_delivery:2');
    expect(cairo.value, '10 ج.م + 3 ج.م/كم');
    expect(cairo.note, isNull);
    expect(giza.value, cairo.value.replaceFirst('10 ج.م', '15 ج.م'));
    expect(giza.note, kFinInheritsDefault);
  });

  test('أجر المندوب خمس أجزاء (فيهم سعر الأوردر)، ومفيش أي جمع أو فرق مع سعر العميل', () {
    final s = buildFinancialSettings(vals, govs);
    final pay = rowOf(s, 'courier_pay:1');
    expect(pay.value, contains('5 ج.م'));
    expect(pay.value, contains('18 ج.م'));
    expect(pay.value, contains(kFinPayDeliveryFee));
    expect(pay.value, contains(kFinPayOrderFee));
    expect(pay.value, contains('7 ج.م'));
    for (final r in s.sections.expand((x) => x.rows)) {
      expect(r.value, isNot(contains('فرق')));
      expect(r.value, isNot(contains('صافي')));
      expect(r.value, isNot(contains('ربح')));
    }
  });

  test('الكتابة مسموحة في الـrepo بس وعلى settings — والشاشة نفسها مش بتكتب', () {
    final page = File(
            'lib/features/financial_settings/presentation/financial_settings_page.dart')
        .readAsStringSync();
    for (final bad in ['Api.i.put', 'Api.i.del', 'Api.i.post']) {
      expect(page.contains(bad), isFalse,
          reason: 'الشاشة بتروح للـAPI مباشرة — لازم تعدّي على repo.save');
    }
    final repo = File('lib/features/financial_settings/domain/financial_settings_repo.dart')
        .readAsStringSync();
    expect(repo.contains("Api.i.put('settings'"), isTrue,
        reason: 'الحفظ لازم يكون على admin/settings بس');
    for (final bad in ['Api.i.del', 'Api.i.post']) {
      expect(repo.contains(bad), isFalse);
    }
  });
}
