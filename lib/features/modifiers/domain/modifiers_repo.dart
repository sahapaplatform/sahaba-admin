import '../../../core/network/api.dart';

/// بيانات الإضافات مجمّعة: المجموعات والخيارات اللى جوّاها.
class ModifiersData {
  const ModifiersData(this.groups, this.options);
  final List<Map<String, dynamic>> groups;
  final List<Map<String, dynamic>> options;
}

/// الواجهة اللى شاشة الإضافات بتتكلم بيها مع الـAPI.
abstract class ModifiersRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<ModifiersData> data(String restaurantId);
  void clearCache();

  Future<void> saveGroup({String? id, required String restaurantId, required Map<String, dynamic> body});
  Future<void> deleteGroup(String id);
  Future<void> setGroupActive(String id, bool value);

  Future<void> saveOption({
    String? id,
    required String restaurantId,
    required String groupId,
    required Map<String, dynamic> body,
  });
  Future<void> deleteOption(String id);
  Future<void> setOptionActive(String id, bool value);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiModifiersRepo implements ModifiersRepo {
  const ApiModifiersRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<ModifiersData> data(String restaurantId) async {
    final q = {'restaurant_id': restaurantId};
    final g = await Api.i.list('modifier-groups', query: q);
    final o = await Api.i.list('modifier-options', query: q);
    return ModifiersData(g, o);
  }

  @override
  void clearCache() => Api.i.clearCache();

  @override
  Future<void> saveGroup({String? id, required String restaurantId, required Map<String, dynamic> body}) =>
      id == null
          ? Api.i.create('modifier-groups', {'restaurant_id': restaurantId, 'is_active': true, ...body})
          : Api.i.update('modifier-groups', id, body);

  @override
  Future<void> deleteGroup(String id) => Api.i.remove('modifier-groups', id);

  @override
  Future<void> setGroupActive(String id, bool value) => Api.i.update('modifier-groups', id, {'is_active': value});

  @override
  Future<void> saveOption({
    String? id,
    required String restaurantId,
    required String groupId,
    required Map<String, dynamic> body,
  }) =>
      id == null
          ? Api.i.create('modifier-options', {
              'restaurant_id': restaurantId,
              'modifier_group_id': groupId,
              'is_active': true,
              ...body,
            })
          : Api.i.update('modifier-options', id, body);

  @override
  Future<void> deleteOption(String id) => Api.i.remove('modifier-options', id);

  @override
  Future<void> setOptionActive(String id, bool value) => Api.i.update('modifier-options', id, {'is_active': value});
}
