import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/menu/domain/menu_repo.dart';
import 'package:sahaba_admin/features/menu/state/menu_cubit.dart';

class _FakeRepo implements MenuRepo {
  _FakeRepo({this.failWrites = false});

  final bool failWrites;
  final categories = <({String? id, Map<String, dynamic> body})>[];
  final items = <({String? id, String categoryId, Map<String, dynamic> body})>[];
  final variants = <({String? id, String itemId, Map<String, dynamic> body})>[];
  final links = <String>[];
  final unlinks = <String>[];
  final available = <String>[];
  int cleared = 0;
  int menus = 0;

  static final _data = MenuData(
    [
      {'id': 'c1', 'name': 'برجر', 'is_active': true},
      {'id': 'c2', 'name': 'مشروبات', 'is_active': false},
    ],
    [
      {'id': 'i1', 'category_id': 'c1', 'name': 'تشيز برجر', 'pricing_mode': 'single', 'base_price': 90, 'is_available': true},
      {'id': 'i2', 'category_id': 'c1', 'name': 'دبل برجر', 'pricing_mode': 'variants', 'is_available': false},
      {'id': 'i3', 'category_id': 'c2', 'name': 'بيبسي', 'pricing_mode': 'single', 'base_price': 20, 'is_available': true},
    ],
    [
      {'id': 'v1', 'menu_item_id': 'i2', 'variant_name': 'وسط', 'price': 120, 'is_available': true},
    ],
    [
      {'id': 'g1', 'name': 'إضافات'},
    ],
  );

  void _maybeFail() {
    if (failWrites) throw ApiException('CONFLICT', 409);
  }

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
        {'id': 'r2', 'number': 2, 'name': 'متجر تاني'},
      ];

  @override
  Future<MenuData> menu(String restaurantId) async {
    menus++;
    return _data;
  }

  @override
  void clearCache() => cleared++;

  @override
  Future<void> saveCategory({String? id, required String restaurantId, required Map<String, dynamic> body}) async {
    _maybeFail();
    categories.add((id: id, body: body));
  }

  @override
  Future<void> deleteCategory(String id) async => _maybeFail();

  @override
  Future<void> saveItem({
    String? id,
    required String restaurantId,
    required String categoryId,
    required Map<String, dynamic> body,
  }) async {
    _maybeFail();
    items.add((id: id, categoryId: categoryId, body: body));
  }

  @override
  Future<void> deleteItem(String id) async => _maybeFail();

  @override
  Future<void> setItemAvailable(String id, bool value) async {
    _maybeFail();
    available.add('$id=$value');
  }

  @override
  Future<void> saveVariant({String? id, required String restaurantId, required String itemId, required Map<String, dynamic> body}) async {
    _maybeFail();
    variants.add((id: id, itemId: itemId, body: body));
  }

  @override
  Future<void> deleteVariant(String id) async => _maybeFail();

  @override
  Future<void> setVariantAvailable(String id, bool value) async => available.add('v$id=$value');

  @override
  Future<Set<String>> itemGroupLinks(String itemId) async => {'g1'};

  @override
  Future<void> linkGroup(String itemId, String groupId) async => links.add('$itemId>$groupId');

  @override
  Future<void> unlinkGroup(String itemId, String groupId) async => unlinks.add('$itemId<$groupId');
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('الفتح: بيجيب المتاجر، يختار الأول، ويحمّل منيوه', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    expect(c.state.restaurants.length, 2);
    expect(c.state.rid, 'r1');
    expect(c.state.data, isNotNull);
    expect(c.state.data!.cats.length, 2);
    expect(repo.menus, 1);
  });

  test('اختيار متجر تاني بيعيد التحميل', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    c.setRestaurant('r2');
    await _settle();
    expect(c.state.rid, 'r2');
    expect(repo.menus, 2);
  });

  test('البحث: اسم صنف بيورى قسمه، واسم قسم بيورى كل أصنافه', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    final d = c.state.data!;

    final byItem = MenuCubit.visibleCats(d, 'تشيز');
    expect(byItem.map((x) => x['id']), ['c1']);
    expect(MenuCubit.visibleItems(d, byItem.first, 'تشيز').map((x) => x['id']), ['i1']);

    final byCat = MenuCubit.visibleCats(d, 'مشروبات');
    expect(byCat.map((x) => x['id']), ['c2']);
    expect(MenuCubit.visibleItems(d, byCat.first, 'مشروبات').map((x) => x['id']), ['i3']);

    expect(MenuCubit.visibleCats(d, '   ').length, 2);
  });

  test('حفظ قسم بيرجع kSaved وبينادى الـrepo بالجسم الصح', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    final res = await c.saveCategory(body: {'name': 'حلويات'});
    expect(res, (kSaved, false));
    expect(repo.categories.single.id, isNull);
    expect(repo.categories.single.body['name'], 'حلويات');
    expect(c.state.busy, isFalse);
  });

  test('خطأ من السيرفر بيرجع رسالته ومش بيرمي', () async {
    final repo = _FakeRepo(failWrites: true);
    final c = MenuCubit(repo: repo);
    await _settle();
    final res = await c.deleteItem('i1');
    expect(res.$2, isTrue);
    expect(res.$1, contains('موجود'));
  });

  test('تبديل «متاح» نجاحه مالوش رسالة', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    final res = await c.setItemAvailable('i1', false);
    expect(res, (null, false));
    expect(repo.available, ['i1=false']);
  });

  test('حفظ صنف موجود بيظبط روابط مجموعات الإضافات', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    await c.saveItem(
      id: 'i1',
      categoryId: 'c1',
      body: {'name': 'تشيز برجر'},
      link: {'g2'},
      unlink: {'g1'},
    );
    expect(repo.items.single.id, 'i1');
    expect(repo.links, ['i1>g2']);
    expect(repo.unlinks, ['i1<g1']);
  });

  test('صنف جديد بيتبعت بمتجر وقسم', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    await c.saveItem(categoryId: 'c2', body: {'name': 'شاي'});
    expect(repo.items.single.id, isNull);
    expect(repo.items.single.categoryId, 'c2');
  });

  test('Pull-to-refresh بيمسح الكاش', () async {
    final repo = _FakeRepo();
    final c = MenuCubit(repo: repo);
    await _settle();
    await c.reload();
    expect(repo.cleared, 1);
  });
}
