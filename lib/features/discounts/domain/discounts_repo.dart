import '../../../core/network/api.dart';

/// الواجهة اللى شاشة الخصومات بتتكلم بيها مع البيانات.
abstract class DiscountsRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<List<Map<String, dynamic>>> list();
  Future<List<Map<String, dynamic>>> items(String restaurantId);
  Future<void> create(Map<String, dynamic> body);
  Future<void> update(String id, Map<String, dynamic> body);
  Future<void> remove(String id);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiDiscountsRepo implements DiscountsRepo {
  const ApiDiscountsRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<List<Map<String, dynamic>>> list() => Api.i.list('discounts');

  @override
  Future<List<Map<String, dynamic>>> items(String restaurantId) =>
      Api.i.list('items', query: {'restaurant_id': restaurantId});

  @override
  Future<void> create(Map<String, dynamic> body) async {
    await Api.i.create('discounts', body);
  }

  @override
  Future<void> update(String id, Map<String, dynamic> body) async {
    await Api.i.update('discounts', id, body);
  }

  @override
  Future<void> remove(String id) => Api.i.remove('discounts', id);

  @override
  void clearCache() => Api.i.clearCache();
}
