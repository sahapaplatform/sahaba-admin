import '../../../core/network/api.dart';

/// بيانات منيو المتجر مجمّعة: الأقسام، الأصناف، الأحجام، ومجموعات الإضافات.
class MenuData {
  const MenuData(this.cats, this.items, this.variants, this.groups);
  final List<Map<String, dynamic>> cats;
  final List<Map<String, dynamic>> items;
  final List<Map<String, dynamic>> variants;
  final List<Map<String, dynamic>> groups;
}

/// الواجهة اللى شاشة المنيو بتتكلم بيها مع الـAPI.
abstract class MenuRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<MenuData> menu(String restaurantId);
  void clearCache();

  Future<void> saveCategory({
    String? id,
    required String restaurantId,
    required Map<String, dynamic> body,
  });
  Future<void> deleteCategory(String id);

  Future<void> saveItem({
    String? id,
    required String restaurantId,
    required String categoryId,
    required Map<String, dynamic> body,
  });
  Future<void> deleteItem(String id);
  Future<void> setItemAvailable(String id, bool value);

  Future<void> saveVariant({
    String? id,
    required String restaurantId,
    required String itemId,
    required Map<String, dynamic> body,
  });
  Future<void> deleteVariant(String id);
  Future<void> setVariantAvailable(String id, bool value);

  /// مجموعات الإضافات المربوطة بصنف (بتتقرا وقت فتح حوار التعديل).
  Future<Set<String>> itemGroupLinks(String itemId);
  Future<void> linkGroup(String itemId, String groupId);
  Future<void> unlinkGroup(String itemId, String groupId);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiMenuRepo implements MenuRepo {
  const ApiMenuRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<MenuData> menu(String restaurantId) async {
    final q = {'restaurant_id': restaurantId};
    final r = await Future.wait([
      Api.i.list('categories', query: q),
      Api.i.list('items', query: q),
      Api.i.list('variants', query: q),
      Api.i.list('modifier-groups', query: q),
    ]);
    return MenuData(r[0], r[1], r[2], r[3]);
  }

  @override
  void clearCache() => Api.i.clearCache();

  @override
  Future<void> saveCategory({
    String? id,
    required String restaurantId,
    required Map<String, dynamic> body,
  }) =>
      id == null
          ? Api.i.create('categories', {'restaurant_id': restaurantId, ...body})
          : Api.i.update('categories', id, body);

  @override
  Future<void> deleteCategory(String id) => Api.i.remove('categories', id);

  @override
  Future<void> saveItem({
    String? id,
    required String restaurantId,
    required String categoryId,
    required Map<String, dynamic> body,
  }) =>
      id == null
          ? Api.i.create('items', {
              'restaurant_id': restaurantId,
              'category_id': categoryId,
              ...body,
            })
          : Api.i.update('items', id, body);

  @override
  Future<void> deleteItem(String id) => Api.i.remove('items', id);

  @override
  Future<void> setItemAvailable(String id, bool value) =>
      Api.i.update('items', id, {'is_available': value});

  @override
  Future<void> saveVariant({
    String? id,
    required String restaurantId,
    required String itemId,
    required Map<String, dynamic> body,
  }) =>
      id == null
          ? Api.i.create('variants', {
              'restaurant_id': restaurantId,
              'menu_item_id': itemId,
              'is_available': true,
              ...body,
            })
          : Api.i.update('variants', id, body);

  @override
  Future<void> deleteVariant(String id) => Api.i.remove('variants', id);

  @override
  Future<void> setVariantAvailable(String id, bool value) =>
      Api.i.update('variants', id, {'is_available': value});

  @override
  Future<Set<String>> itemGroupLinks(String itemId) async {
    final j = await Api.i.get('item-modifier-groups', query: {'menu_item_id': itemId});
    return {
      for (final l in ((j as Map)['links'] as List)) (l as Map)['modifier_group_id'] as String,
    };
  }

  @override
  Future<void> linkGroup(String itemId, String groupId) => Api.i
      .post('item-modifier-groups', {'menu_item_id': itemId, 'modifier_group_id': groupId});

  @override
  Future<void> unlinkGroup(String itemId, String groupId) => Api.i
      .del('item-modifier-groups', {'menu_item_id': itemId, 'modifier_group_id': groupId});
}
