import 'dart:convert';

import '../../../core/network/api.dart';

/// سعر توصيل العميل لمحافظة: الرسم الثابت + سعر الكيلو (نص، زى ما هو في الفورم).
typedef CustomerDeliveryRate = ({String base, String perKm});

/// كل اللي شاشة «سعر توصيل سحابة» محتاجاه: المحافظات، السقف، الافتراضي، وصف لكل محافظة.
typedef CustomerDeliverySnapshot = ({
  List<Map<String, dynamic>> govs,
  String maxKm,
  CustomerDeliveryRate def,
  Map<int, CustomerDeliveryRate> byGov,
});

/// المصدر الوحيد: admin/settings — مفاتيح `customer_delivery:<gov>` + `customer_delivery:default`
/// + `customer_delivery_max_km`. نفس المفاتيح اللي `private.delivery_fee_for` بيقراها في sahaba-db.
/// مفيش أي علاقة بأجر المندوب (`courier_pay:*`) — لا نفس الشاشة ولا نفس الحساب.
abstract class CustomerDeliveryRepo {
  Future<CustomerDeliverySnapshot> load();
  Future<void> save({
    required String maxKm,
    required CustomerDeliveryRate def,
    required Map<int, CustomerDeliveryRate> byGov,
  });
}

class ApiCustomerDeliveryRepo implements CustomerDeliveryRepo {
  const ApiCustomerDeliveryRepo();

  static const _prefix = 'customer_delivery:';

  @override
  Future<CustomerDeliverySnapshot> load() async {
    final g = await Api.i.get('governorates') as Map;
    final s = await Api.i.get('settings') as Map;
    final govs = (g['governorates'] as List).cast<Map<String, dynamic>>();
    final vals = {
      for (final r in (s['settings'] as List).cast<Map>()) '${r['key']}': '${r['value']}',
    };
    final byGov = <int, CustomerDeliveryRate>{};
    for (final e in vals.entries) {
      if (!e.key.startsWith(_prefix)) continue;
      final id = int.tryParse(e.key.substring(_prefix.length));
      if (id != null) byGov[id] = _rate(vals[e.key]);
    }
    return (
      govs: govs,
      maxKm: vals['customer_delivery_max_km'] ?? '',
      def: _rate(vals['${_prefix}default']),
      byGov: byGov,
    );
  }

  @override
  Future<void> save({
    required String maxKm,
    required CustomerDeliveryRate def,
    required Map<int, CustomerDeliveryRate> byGov,
  }) async {
    String enc(CustomerDeliveryRate r) => jsonEncode({
          'base': num.tryParse(r.base.trim()) ?? 0,
          'per_km': num.tryParse(r.perKm.trim()) ?? 0,
        });
    await Api.i.put('settings', {
      'customer_delivery_max_km': maxKm.trim(),
      '${_prefix}default': enc(def),
      for (final e in byGov.entries) '$_prefix${e.key}': enc(e.value),
    });
  }

  static CustomerDeliveryRate _rate(String? raw) {
    try {
      final m = jsonDecode(raw ?? '') as Map;
      return (base: '${m['base'] ?? ''}', perKm: '${m['per_km'] ?? ''}');
    } catch (_) {
      return (base: '', perKm: '');
    }
  }
}
