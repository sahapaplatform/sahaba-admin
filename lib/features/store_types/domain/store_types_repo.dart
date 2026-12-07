import '../../../core/network/api.dart';

/// الواجهة اللى شاشة التصنيفات الرئيسية بتتكلم بيها مع البيانات.
abstract class StoreTypesRepo {
  Future<List<Map<String, dynamic>>> list();
  Future<Map<String, int>> restaurantCounts();
  Future<Map<String, int>> categoryCounts();
  Future<void> setActive(String id, bool active);
  Future<void> remove(String id);
  Future<void> save({String? id, required Map<String, dynamic> body});
  Future<String> uploadImage(List<int> bytes, String ext);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiStoreTypesRepo implements StoreTypesRepo {
  const ApiStoreTypesRepo();

  @override
  Future<List<Map<String, dynamic>>> list() => Api.i.list('store-types');

  Future<Map<String, int>> _counts(String path) async {
    final rows = await Api.i.list(path);
    final m = <String, int>{};
    for (final r in rows) {
      final k = '${r['store_type_id'] ?? ''}';
      if (k.isEmpty) continue;
      m[k] = (m[k] ?? 0) + 1;
    }
    return m;
  }

  @override
  Future<Map<String, int>> restaurantCounts() => _counts('restaurants');

  @override
  Future<Map<String, int>> categoryCounts() => _counts('food-categories');

  @override
  Future<void> setActive(String id, bool active) =>
      Api.i.update('store-types', id, {'is_active': active});

  @override
  Future<void> remove(String id) => Api.i.remove('store-types', id);

  @override
  Future<void> save({String? id, required Map<String, dynamic> body}) =>
      id == null
      ? Api.i.create('store-types', body)
      : Api.i.update('store-types', id, body);

  @override
  Future<String> uploadImage(List<int> bytes, String ext) =>
      Api.i.uploadPublicImage('store-types', ext, bytes);

  @override
  void clearCache() => Api.i.clearCache();
}
