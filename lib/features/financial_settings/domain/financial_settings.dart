import 'dart:convert';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/format.dart';

/// صف واحد في شاشة الإعدادات المالية.
///
/// [key] هو مفتاح `platform_settings` اللى القيمة بتتقري منه — مكتوب في الشاشة
/// نفسها عشان أي رقم يتتبع لمصدره. [ownerPath] مسار الشاشة اللى بتملك المفتاح
/// (زرار «تعديل»)، و`null` معناها مفيش شاشة تحرير، وده بيتقال صريح في [note].
typedef FinRow = ({String label, String value, String key, String? ownerPath, String? note});

/// مجموعة صفوف في الشاشة، وليها نفس فكرة [FinRow.ownerPath] على مستوى المجموعة.
typedef FinSection = ({String title, String tip, String? ownerPath, List<FinRow> rows});

typedef FinancialSettingsSnapshot = ({List<FinSection> sections, Map<String, String> vals});

const String kFinDash = '—';

/// المفتاح الواحد بيتكتب من شاشة واحدة بس: الشاشة دي بتعرض كل رقم وبتودّي على
/// الشاشة اللي بتحرّره. الأرقام اللي ملهاش شاشة تانية (ownerPath = null) بتتعدّل
/// هنا في نفس الشاشة من كارت «أرقام ملهاش شاشة تانية» — مفيش مفتاح من مكانين.
FinancialSettingsSnapshot buildFinancialSettings(
  Map<String, String> vals,
  List<Map<String, dynamic>> govs,
) {
  String v(String k) => (vals[k] ?? '').trim();

  final sections = <FinSection>[];

  // ---- رسوم العميل ----
  final byGov = _jsonMap(v('fees.customer_by_gov'));
  final byGovCount = byGov.keys.where((k) => int.tryParse(k) != null).length;
  sections.add((
    title: kFinGroupFees,
    tip: kFinGroupFeesTip,
    ownerPath: 'settings',
    rows: [
      (label: kFinCustomerPct, value: _pct(v('fees.customer_pct')), key: 'fees.customer_pct', ownerPath: 'settings', note: null),
      (label: kFinCustomerFixed, value: _egp(v('fees.customer_fixed')), key: 'fees.customer_fixed', ownerPath: 'settings', note: null),
      (
        label: kFinCustomerByGov,
        value: byGovCount == 0 ? kFinCustomerByGovNone : kFinCustomerByGovCount(byGovCount),
        key: 'fees.customer_by_gov',
        ownerPath: 'settings',
        note: null,
      ),
    ],
  ));

  // ---- رسوم البوابة ----
  sections.add((
    title: kFinGroupGateway,
    tip: kFinGroupGatewayTip,
    ownerPath: 'settings',
    rows: [
      (label: kFinGatewayPct, value: _pct(v('fees.gateway_pct')), key: 'fees.gateway_pct', ownerPath: 'settings', note: null),
      (label: kFinGatewayFixed, value: _egp(v('fees.gateway_fixed')), key: 'fees.gateway_fixed', ownerPath: 'settings', note: null),
    ],
  ));

  // ---- الضريبة ----
  sections.add((
    title: kFinGroupTax,
    tip: kFinGroupTaxTip,
    ownerPath: 'settings',
    rows: [
      (label: kFinTaxPct, value: _pct(v('tax.default_pct')), key: 'tax.default_pct', ownerPath: 'settings', note: null),
    ],
  ));

  // ---- الإعلانات ----
  final blockTitle = v('ads.block_title');
  sections.add((
    title: kFinGroupAds,
    tip: kFinGroupAdsTip,
    ownerPath: 'ads-prices',
    rows: [
      (label: kFinAdsDailyPrice, value: _egp(v('ads.daily_price')), key: 'ads.daily_price', ownerPath: null, note: kFinEditedHere),
      (label: kFinAdsAllPrice, value: _egp(v('ads.all_daily_price')), key: 'ads.all_daily_price', ownerPath: 'ads-prices', note: null),
      (label: kFinAdsMinDays, value: _days(v('ads.min_days')), key: 'ads.min_days', ownerPath: null, note: kFinEditedHere),
      (
        label: kFinAdsBlockTitle,
        value: blockTitle.isEmpty ? kFinAdsBlockTitleEmpty : blockTitle,
        key: 'ads.block_title',
        ownerPath: null,
        note: kFinEditedHere,
      ),
    ],
  ));

  // ---- توصيل العميل، لكل محافظة ----
  final cdDef = _jsonMap(v('customer_delivery:default'));
  final cdRows = <FinRow>[
    (label: kFinMaxKm, value: _km(v('customer_delivery_max_km')), key: 'customer_delivery_max_km', ownerPath: 'customer-delivery', note: null),
    (label: kFinDefaultRate, value: _cdRate(cdDef), key: 'customer_delivery:default', ownerPath: 'customer-delivery', note: null),
  ];
  for (final g in govs) {
    final id = g['id'];
    final raw = vals['customer_delivery:$id'];
    final own = _jsonMap(raw);
    final inherited = own.isEmpty;
    cdRows.add((
      label: '${g['name_ar'] ?? id}',
      value: _cdRate(inherited ? cdDef : own),
      key: 'customer_delivery:$id',
      ownerPath: 'customer-delivery',
      note: inherited ? kFinInheritsDefault : null,
    ));
  }
  sections.add((title: kFinGroupCustomerDelivery, tip: kFinGroupCustomerDeliveryTip, ownerPath: 'customer-delivery', rows: cdRows));

  // ---- أجر المندوب، لكل محافظة ----
  final payDef = _jsonMap(v('courier_pay:default'));
  final payRows = <FinRow>[
    (label: kFinMaxKm, value: _km(v('courier_pay_max_km')), key: 'courier_pay_max_km', ownerPath: null, note: kFinEditedHere),
    (label: kFinMissingKm, value: _km(v('courier_pay_missing_km')), key: 'courier_pay_missing_km', ownerPath: null, note: kFinEditedHere),
    (label: kFinDefaultRate, value: _payRate(payDef), key: 'courier_pay:default', ownerPath: 'courier-pay', note: null),
  ];
  for (final g in govs) {
    final id = g['id'];
    final raw = vals['courier_pay:$id'];
    final own = _jsonMap(raw);
    final inherited = own.isEmpty;
    payRows.add((
      label: '${g['name_ar'] ?? id}',
      value: _payRate(inherited ? payDef : own),
      key: 'courier_pay:$id',
      ownerPath: 'courier-pay',
      note: inherited ? kFinInheritsDefault : null,
    ));
  }
  sections.add((title: kFinGroupCourierPay, tip: kFinGroupCourierPayTip, ownerPath: 'courier-pay', rows: payRows));

  // ---- حدود ومديونية ----
  sections.add((
    title: kFinGroupLimits,
    tip: kFinGroupLimitsTip,
    ownerPath: 'settings',
    rows: [
      (label: kFinDebtCap, value: _egp(v('merchant_debt_cap')), key: 'merchant_debt_cap', ownerPath: 'settings', note: null),
      (label: kFinGraceDays, value: _days(v('subscription_grace_days')), key: 'subscription_grace_days', ownerPath: 'settings', note: null),
    ],
  ));

  return (sections: sections, vals: vals);
}

Map<String, String> _jsonMap(String? raw) {
  if (raw == null || raw.isEmpty) return const <String, String>{};
  try {
    final m = jsonDecode(raw);
    if (m is Map) return {for (final e in m.entries) '${e.key}': '${e.value ?? ''}'};
  } catch (_) {
    return const <String, String>{};
  }
  return const <String, String>{};
}

String _pct(String s) => s.isEmpty ? kFinDash : '$s%';

String _egp(String s) => s.isEmpty ? kFinDash : money(s);

/// سعر الكيلو: الرقم هو مبلغ لكل كم، والقيمة نفسها بتتنسّق بـmoney().
String _rate(String s) => s.isEmpty ? kFinDash : '${money(s)}/كم';

String _km(String s) => s.isEmpty ? kFinDash : '$s كم';

String _days(String s) => s.isEmpty ? kFinDash : '$s يوم';

String _cdRate(Map<String, String> m) {
  if (m.isEmpty) return kFinDash;
  return '${_egp(m['base'] ?? '')} + ${_rate(m['per_km'] ?? '')}';
}

String _payRate(Map<String, String> m) {
  if (m.isEmpty) return kFinDash;
  return '$kFinPayPickup ${_egp(m['pickup_fee'] ?? '')} · '
      '$kFinPayPickupPerKm ${_rate(m['per_km_pickup'] ?? '')} · '
      '$kFinPayDeliveryPerKm ${_rate(m['per_km_delivery'] ?? '')} · '
      '$kFinPayDeliveryFee ${_egp(m['delivery_fee'] ?? '')} · '
      '$kFinPayOrderFee ${_egp(m['order_fee'] ?? '')}';
}
