import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/modifiers/domain/modifiers_repo.dart';
import 'package:sahaba_admin/features/modifiers/presentation/modifiers_page.dart';

/// الخيارات بتيجى فى قائمة منفصلة عن المجموعات (نفس شكل رد الـAPI).
/// الاختبار بيثبت إن عدّاد الخيارات المفعّلة بيتحسب من القائمة دى،
/// فمجموعة عندها 3 مفعّلة (+1 مقفولة) تقبل 1 و2 و3 وترفض 4، ومجموعة عندها 4 تقبل 4.
class _FakeRepo implements ModifiersRepo {
  final saves = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> restaurants() async =>
      [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
      ];

  @override
  Future<ModifiersData> data(String restaurantId) async => const ModifiersData(
        [
          {'id': 'g3', 'name': 'تلاتة', 'is_active': true, 'min_select': 0},
          {'id': 'g4', 'name': 'أربعة', 'is_active': true, 'min_select': 0},
        ],
        [
          {'id': 'a1', 'modifier_group_id': 'g3', 'name': 'أ', 'price': 1, 'is_active': true},
          {'id': 'a2', 'modifier_group_id': 'g3', 'name': 'ب', 'price': 1, 'is_active': true},
          {'id': 'a3', 'modifier_group_id': 'g3', 'name': 'ج', 'price': 1, 'is_active': true},
          {'id': 'a4', 'modifier_group_id': 'g3', 'name': 'د', 'price': 1, 'is_active': false},
          {'id': 'b1', 'modifier_group_id': 'g4', 'name': '1', 'price': 1, 'is_active': true},
          {'id': 'b2', 'modifier_group_id': 'g4', 'name': '2', 'price': 1, 'is_active': true},
          {'id': 'b3', 'modifier_group_id': 'g4', 'name': '3', 'price': 1, 'is_active': true},
          {'id': 'b4', 'modifier_group_id': 'g4', 'name': '4', 'price': 1, 'is_active': true},
        ],
      );

  @override
  void clearCache() {}

  @override
  Future<void> saveGroup({String? id, required String restaurantId, required Map<String, dynamic> body}) async {
    saves.add({'id': id, ...body});
  }

  @override
  Future<void> deleteGroup(String id) async {}

  @override
  Future<void> setGroupActive(String id, bool value) async {}

  @override
  Future<void> saveOption({
    String? id,
    required String restaurantId,
    required String groupId,
    required Map<String, dynamic> body,
  }) async {}

  @override
  Future<void> deleteOption(String id) async {}

  @override
  Future<void> setOptionActive(String id, bool value) async {}
}

Finder _groupEdit(String name) => find
    .descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(Card)),
      matching: find.byIcon(Icons.edit_outlined),
    )
    .first;

Finder get _minSelectField => find.descendant(
      of: find.byType(FormDialog),
      matching: find.byType(TextField),
    );

Future<void> _open(WidgetTester tester, String name) async {
  await tester.tap(_groupEdit(name));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _saveWith(WidgetTester tester, String value) async {
  await tester.enterText(_minSelectField.at(2), value);
  await tester.pump();
  await tester.tap(find.text(kSave));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('min_select بيتحسب من خيارات المجموعة المفعّلة', (tester) async {
    final repo = _FakeRepo();
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ModifiersPage(repo: repo))));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // مجموعة عندها 3 خيارات مفعّلة: 1 مقبول ويتحفظ.
    await _open(tester, 'تلاتة');
    await _saveWith(tester, '1');
    expect(repo.saves.length, 1);
    expect(repo.saves.single['id'], 'g3');
    expect(repo.saves.single['min_select'], 1);
    expect(find.byType(FormDialog), findsNothing);

    // 3 (حد المجموعة) مقبول برضه.
    await _open(tester, 'تلاتة');
    await _saveWith(tester, '3');
    expect(repo.saves.length, 2);
    expect(repo.saves.last['min_select'], 3);

    // 4 أكبر من عدد الخيارات المفعّلة: مرفوض برسالة، ومفيش حفظ.
    await _open(tester, 'تلاتة');
    await _saveWith(tester, '4');
    expect(repo.saves.length, 2, reason: 'القيمة الأكبر من عدد الخيارات لازم تترفض');
    expect(find.textContaining('أكبر من عدد الخيارات'), findsOneWidget);
    expect(find.byType(FormDialog), findsOneWidget, reason: 'النافذة تفضل مفتوحة بعد الرفض');

    // مجموعة عندها 4 خيارات مفعّلة: 4 مقبول.
    await tester.tap(find.text(kAuditActionCancel).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _open(tester, 'أربعة');
    await _saveWith(tester, '4');
    expect(repo.saves.length, 3);
    expect(repo.saves.last['id'], 'g4');
    expect(repo.saves.last['min_select'], 4);

    // استنى شريط الرسالة يقفل (3.5 ثانية) عشان مايفضلش timer معلّق بعد الاختبار.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
  });
}
