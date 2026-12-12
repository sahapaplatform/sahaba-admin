import 'dart:convert';

import '../../../core/network/api.dart';

/// صف أجر محافظة زى ما جاي من السيرفر (من غير مفتاح داخلى للشاشة).
typedef CourierPayRowSnapshot = ({int? govId, Map<String, String> pay});

/// الداتا اللى شاشة أجر المندوب بتحتاجها مرة واحدة.
typedef CourierPaySnapshot = ({
  List<Map<String, dynamic>> govs,
  Map<String, String> def,
  List<CourierPayRowSnapshot> rows,
  // استثناءات الحالات غير الناجحة (courier_pay_exception:*): الافتراضي + أي محافظة ليها صف.
  Map<String, String> exDef,
  Map<int, Map<String, String>> exRows,
});

/// الواجهة اللى أجر المندوب بيتكلم بيها مع البيانات (admin/courier-pay + admin/governorates).
abstract class CourierPayRepo {
  Future<CourierPaySnapshot> load();
  Future<void> save({int? govId, required Map<String, String> pay});

  /// سعر الأرجل غير الناجحة (`courier_pay_exception:<gov>`) — مفتاح مستقل تمامًا
  /// عن `courier_pay:<gov>`. الـAPI بياخده في نفس الـPUT تحت `exception`.
  Future<void> saveException({int? govId, required Map<String, String> ex});
  Future<void> remove(int govId);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCourierPayRepo implements CourierPayRepo {
  const ApiCourierPayRepo();

  @override
  Future<CourierPaySnapshot> load() async {
    final g = await Api.i.get('governorates') as Map;
    final p = await Api.i.get('courier-pay') as Map;
    final govs = (g['governorates'] as List).cast<Map<String, dynamic>>();
    var def = <String, String>{};
    var exDef = <String, String>{};
    final exRows = <int, Map<String, String>>{};
    final rows = <CourierPayRowSnapshot>[];
    for (final r in (p['rows'] as List).cast<Map>()) {
      final raw = '${r['key']}';
      if (raw.startsWith('courier_pay_exception:')) {
        final g = raw.substring('courier_pay_exception:'.length);
        Map ev;
        try {
          ev = jsonDecode('${r['value']}') as Map;
        } catch (_) {
          continue;
        }
        final rates = {for (final e in ev.entries) '${e.key}': '${e.value ?? ''}'};
        if (g == 'default') {
          exDef = rates;
        } else if (int.tryParse(g) != null) {
          exRows[int.parse(g)] = rates;
        }
        continue;
      }
      final key = raw.replaceFirst('courier_pay:', '');
      Map v;
      try {
        v = jsonDecode('${r['value']}') as Map;
      } catch (_) {
        continue;
      }
      final pay = {for (final e in v.entries) '${e.key}': '${e.value ?? ''}'};
      if (key == 'default') {
        def = pay;
      } else if (int.tryParse(key) != null) {
        rows.add((govId: int.parse(key), pay: pay));
      }
    }
    return (
      govs: govs,
      def: def,
      rows: rows,
      exDef: exDef,
      exRows: exRows,
    );
  }

  @override
  Future<void> save({int? govId, required Map<String, String> pay}) async {
    await Api.i.put('courier-pay', {
      'governorate': govId == null ? null : '$govId',
      'pay': pay,
    });
  }

  @override
  Future<void> saveException({int? govId, required Map<String, String> ex}) async {
    await Api.i.put('courier-pay', {
      'governorate': govId == null ? null : '$govId',
      'exception': {
        'per_km_pickup': ex['per_km_pickup'],
        'pickup_fee': ex['pickup_fee'],
        'per_km_outbound': ex['per_km_outbound'],
        'per_km_return': ex['per_km_return'],
      },
    });
  }

  @override
  Future<void> remove(int govId) async {
    await Api.i.del('courier-pay', {'governorate': '$govId'});
  }

  @override
  void clearCache() => Api.i.clearCache();
}
