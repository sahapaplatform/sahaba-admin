import '../../../core/network/api.dart';

/// الواجهة اللى شاشة الكوبونات بتتكلم بيها مع البيانات.
abstract class CouponsRepo {
  Future<List<Map<String, dynamic>>> list({String? restaurantId});
  Future<List<Map<String, dynamic>>> restaurants();
  Future<void> create(Map<String, dynamic> body);
  Future<void> update(String id, Map<String, dynamic> body);
  Future<void> setActive(String id, bool active);
  Future<void> remove(String id);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCouponsRepo implements CouponsRepo {
  const ApiCouponsRepo();

  @override
  Future<List<Map<String, dynamic>>> list({String? restaurantId}) => Api.i.list(
    'coupons',
    query: restaurantId == null ? null : {'restaurant_id': restaurantId},
  );

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<void> create(Map<String, dynamic> body) async =>
      Api.i.create('coupons', body);

  @override
  Future<void> update(String id, Map<String, dynamic> body) =>
      Api.i.update('coupons', id, body);

  @override
  Future<void> setActive(String id, bool active) =>
      Api.i.update('coupons', id, {'is_active': active});

  @override
  Future<void> remove(String id) => Api.i.remove('coupons', id);

  @override
  void clearCache() => Api.i.clearCache();
}
