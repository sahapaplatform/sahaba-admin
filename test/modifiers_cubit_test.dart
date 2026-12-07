import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/modifiers/domain/modifiers_repo.dart';
import 'package:sahaba_admin/features/modifiers/state/modifiers_cubit.dart';

class _FakeRepo implements ModifiersRepo {
  _FakeRepo({this.failWrites = false});
  final bool failWrites;
  final groups = <({String? id, Map<String, dynamic> body})>[];
  final options = <({String? id, String groupId, Map<String, dynamic> body})>[];
  final toggles = <String>[];
  int cleared = 0;
  int loads = 0;

  static const _data = ModifiersData(
    [
      {'id': 'g1', 'name': 'إضافات البرجر', 'is_active': true},
      {'id': 'g2', 'name': 'درجة السواء', 'is_active': false},
    ],
    [
      {'id': 'o1', 'modifier_group_id': 'g1', 'name': 'جبنة شيدر', 'price': 10, 'is_active': true},
      {'id': 'o3', 'modifier_group_id': 'g2', 'name': 'ميديوم', 'price': 0, 'is_active': true},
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
  Future<ModifiersData> data(String restaurantId) async {
    loads++;
    return _data;
  }

  @override
  void clearCache() => cleared++;

  @override
  Future<void> saveGroup({String? id, required String restaurantId, required Map<String, dynamic> body}) async {
    _maybeFail();
    groups.add((id: id, body: body));
  }

  @override
  Future<void> deleteGroup(String id) async => _maybeFail();

  @override
  Future<void> setGroupActive(String id, bool value) async {
    _maybeFail();
    toggles.add('g$id=$value');
  }

  @override
  Future<void> saveOption({String? id, required String restaurantId, required String groupId, required Map<String, dynamic> body}) async {
    _maybeFail();
    options.add((id: id, groupId: groupId, body: body));
  }

  @override
  Future<void> deleteOption(String id) async => _maybeFail();

  @override
  Future<void> setOptionActive(String id, bool value) async => toggles.add('o$id=$value');
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('الفتح: متاجر + اختيار الأول + تحميل المجموعات', () async {
    final repo = _FakeRepo();
    final c = ModifiersCubit(repo: repo);
    await _settle();
    expect(c.state.restaurants.length, 2);
    expect(c.state.rid, 'r1');
    expect(repo.loads, 1);
    expect(c.state.future, isNotNull);
  });

  test('البحث: اسم خيار بيورى مجموعته', () async {
    final repo = _FakeRepo();
    final c = ModifiersCubit(repo: repo);
    await _settle();
    final d = await c.state.future!;
    expect(ModifiersCubit.visibleGroups(d, 'شيدر').map((g) => g['id']), ['g1']);
    expect(ModifiersCubit.visibleGroups(d, 'سواء').map((g) => g['id']), ['g2']);
    expect(ModifiersCubit.visibleGroups(d, '').length, 2);
  });

  test('حفظ مجموعة/خيار بيرجع kSaved ومبعتش بالجسم الصح', () async {
    final repo = _FakeRepo();
    final c = ModifiersCubit(repo: repo);
    await _settle();
    expect(await c.saveGroup(body: {'name': 'صوص'}), (kSaved, false));
    expect(repo.groups.single.body['name'], 'صوص');
    expect(await c.saveOption(groupId: 'g1', body: {'name': 'مايونيز'}), (kSaved, false));
    expect(repo.options.single.groupId, 'g1');
  });

  test('المسح بيرجع kDeletedF، والخطأ بيرجع رسالته', () async {
    final repo = _FakeRepo();
    final c = ModifiersCubit(repo: repo);
    await _settle();
    expect(await c.deleteGroup('g1'), (kDeletedF, false));
    final bad = _FakeRepo(failWrites: true);
    final c2 = ModifiersCubit(repo: bad);
    await _settle();
    final res = await c2.deleteOption('o1');
    expect(res.$2, isTrue);
    expect(res.$1, contains('موجود'));
  });

  test('تبديل التفعيل نجاحه مالوش رسالة، والـrefresh بيمسح الكاش', () async {
    final repo = _FakeRepo();
    final c = ModifiersCubit(repo: repo);
    await _settle();
    expect(await c.setGroupActive('g1', false), (null, false));
    expect(repo.toggles, ['gg1=false']);
    c.refresh();
    expect(repo.cleared, 1);
  });
}
