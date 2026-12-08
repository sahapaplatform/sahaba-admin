import '../../../core/network/api.dart';

/// الواجهة اللى شاشة مناطق التشغيل بتتكلم بيها مع البيانات.
///
/// من 2026-12-09 التغطية بمفتاحين: المحافظة مفتاح كبير، وكل حي جواها مفتاح لوحده.
///   GET   /admin/coverage        بيرجّع المحافظات ومعاها أحياؤها وعدد المتاجر.
///   PATCH /admin/governorates/`<id>`  مفتاح المحافظة (id رقمى، مش uuid).
///   PATCH /admin/areas/`<id>`         مفتاح الحي + مضلعه.
/// القرار نفسه مش هنا: السيرفر (private.coverage_status) هو المرجع.
abstract class ZonesRepo {
  Future<List<Map<String, dynamic>>> list();
  Future<void> setGovernorateOpen(int id, bool open);
  Future<void> setAreaOpen(String id, bool open);
  Future<void> save({String? id, required Map<String, dynamic> body});
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiZonesRepo implements ZonesRepo {
  const ApiZonesRepo();

  @override
  Future<List<Map<String, dynamic>>> list() async {
    final j = await Api.i.get('coverage') as Map;
    return ((j['governorates'] as List?) ?? const []).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> setGovernorateOpen(int id, bool open) =>
      Api.i.update('governorates', '$id', {'is_open': open});

  @override
  Future<void> setAreaOpen(String id, bool open) =>
      Api.i.update('areas', id, {'is_open': open});

  /// الحفظ من فورم المضلع: الحي موجود بالفعل، فبنسجّل اسمه ومضلعه بس.
  @override
  Future<void> save({String? id, required Map<String, dynamic> body}) async {
    if (id == null) throw Exception('الأحياء بتتضاف من قاعدة البيانات، مش من الشاشة');
    await Api.i.update('areas', id, body);
  }

  @override
  void clearCache() => Api.i.clearCache();
}
