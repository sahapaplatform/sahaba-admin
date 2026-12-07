import 'dart:convert';

import '../../../core/network/api.dart';

/// صف أجر محافظة زى ما جاي من السيرفر (من غير مفتاح داخلى للشاشة).
typedef CourierPayRowSnapshot = ({int? govId, Map<String, String> pay});

/// الداتا اللى شاشة أجر المندوب بتحتاجها مرة واحدة.
typedef CourierPaySnapshot = ({
  List<Map<String, dynamic>> govs,
  Map<String, String> def,
  List<CourierPayRowSnapshot> rows,

  /// الأجر المتوقع لمشوار نموذجي لكل محافظة (مفتاح = id المحافظة) من `samples[].sample.total`.
  /// الخادم هو اللي بيحسبه — الواجهة بتعرضه زي ما هو.
  Map<String, num> samples,

  /// أطوال المشوار النموذجي: `pickup` و`delivery` بالكيلومتر.
  Map<String, num> sampleKm,

  /// أقصى مسافة مدفوعة بالكيلومتر.
  num? maxKm,
});

/// الواجهة اللى أجر المندوب بيتكلم بيها مع البيانات (admin/courier-pay + admin/governorates).
abstract class CourierPayRepo {
  Future<CourierPaySnapshot> load();
  Future<void> save({int? govId, required Map<String, String> pay});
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
    final rows = <CourierPayRowSnapshot>[];
    for (final r in (p['rows'] as List).cast<Map>()) {
      final key = '${r['key']}'.replaceFirst('courier_pay:', '');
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
    final samples = <String, num>{};
    for (final s in (p['samples'] as List? ?? const []).cast<Map>()) {
      final gid = '${s['governorate_id'] ?? ''}';
      final sm = s['sample'];
      final t = sm is Map ? sm['total'] : null;
      if (gid.isNotEmpty && t is num) samples[gid] = t;
    }
    final rawKm = p['sample_km'];
    final sampleKm = <String, num>{
      if (rawKm is Map && rawKm['pickup'] is num) 'pickup': rawKm['pickup'] as num,
      if (rawKm is Map && rawKm['delivery'] is num)
        'delivery': rawKm['delivery'] as num,
    };
    final maxKm = p['max_km'] is num ? p['max_km'] as num : null;
    return (
      govs: govs,
      def: def,
      rows: rows,
      samples: samples,
      sampleKm: sampleKm,
      maxKm: maxKm,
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
  Future<void> remove(int govId) async {
    await Api.i.del('courier-pay', {'governorate': '$govId'});
  }

  @override
  void clearCache() => Api.i.clearCache();
}
