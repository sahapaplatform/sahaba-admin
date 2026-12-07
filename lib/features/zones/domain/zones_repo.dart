import '../../../core/network/api.dart';

/// الواجهة اللى شاشة مناطق التشغيل بتتكلم بيها مع البيانات.
///
/// الـAPI بتاع الباك إند: GET/POST/PATCH/DELETE /admin/service-zones،
/// والمضلع ترتيب كورنرز [[lat, lng], ...] و is_open سويتش.
abstract class ZonesRepo {
  Future<List<Map<String, dynamic>>> list();
  Future<void> save({String? id, required Map<String, dynamic> body});
  Future<void> setOpen(String id, bool open);
  Future<void> remove(String id);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiZonesRepo implements ZonesRepo {
  const ApiZonesRepo();

  @override
  Future<List<Map<String, dynamic>>> list() => Api.i.list('service-zones');

  @override
  Future<void> save({String? id, required Map<String, dynamic> body}) async {
    if (id == null) {
      await Api.i.create('service-zones', body);
    } else {
      await Api.i.update('service-zones', id, body);
    }
  }

  @override
  Future<void> setOpen(String id, bool open) =>
      Api.i.update('service-zones', id, {'is_open': open});

  @override
  Future<void> remove(String id) => Api.i.remove('service-zones', id);

  @override
  void clearCache() => Api.i.clearCache();
}
