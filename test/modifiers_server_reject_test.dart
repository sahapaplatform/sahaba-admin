import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/modifiers/domain/modifiers_repo.dart';
import 'package:sahaba_admin/features/modifiers/presentation/modifiers_page.dart';

/// رفض السيرفر لحفظ المجموعة (مش رفض الواجهة): النافذة تفضل مفتوحة، والقيمة
/// اللى المستخدم كتبها تفضل زى ما هى، والرسالة تظهر جوّه النافذة بالعدّ.
///
/// السيناريو الواقعى: النافذة فاتحة والمجموعة عندها 3 خيارات مفعّلة، وخيار
/// بيتقفل من تاب تانى قبل الحفظ — فالواجهة تعدّى (3)، والسيرفر يرفض لأن المفعّل
/// بقى 1. العدّ اللى بيتعرض لازم يكون عدّ السيرفر، مش عدّ الشاشة القديم.
class _RejectRepo implements ModifiersRepo {
  int dataCalls = 0;
  int saveCalls = 0;

  @override
  Future<List<Map<String, dynamic>>> restaurants() async =>
      [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
      ];

  @override
  Future<ModifiersData> data(String restaurantId) async {
    dataCalls++;
    // أول تحميل: 3 خيارات مفعّلة. بعد الرفض: السيرفر شايف 1 بس.
    final active = dataCalls == 1 ? 3 : 1;
    return ModifiersData(
      [
        {'id': 'g3', 'name': 'تلاتة', 'is_active': true, 'min_select': 0},
      ],
      [
        for (var i = 1; i <= 3; i++)
          {'id': 'a$i', 'modifier_group_id': 'g3', 'name': 'خيار $i', 'price': 1, 'is_active': i <= active},
      ],
    );
  }

  @override
  void clearCache() {}

  @override
  Future<void> saveGroup({String? id, required String restaurantId, required Map<String, dynamic> body}) async {
    saveCalls++;
    throw ApiException('MIN_SELECT_TOO_BIG', 400);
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

void main() {
  testWidgets('رفض السيرفر: النافذة تفضل مفتوحة والقيمة والعدّ جوّه النافذة', (tester) async {
    final repo = _RejectRepo();
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ModifiersPage(repo: repo))));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find
        .descendant(
          of: find.ancestor(of: find.text('تلاتة'), matching: find.byType(Card)),
          matching: find.byIcon(Icons.edit_outlined),
        )
        .first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final fields = find.descendant(of: find.byType(FormDialog), matching: find.byType(TextField));
    await tester.enterText(fields.at(2), '2');
    await tester.pump();
    await tester.tap(find.text(kSave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.saveCalls, 1, reason: 'الواجهة عدّت 2 من 3، فالإرسال للسيرفر حصل');
    expect(find.byType(FormDialog), findsOneWidget, reason: 'النافذة تفضل مفتوحة بعد رفض السيرفر');
    final field = tester.widget<TextField>(fields.at(2));
    expect(field.controller?.text, '2', reason: 'القيمة اللى كتبها المستخدم تفضل زى ما هى');
    // العدّ من السيرفر (1) مش من الشاشة (3).
    expect(find.textContaining('أكبر من عدد الخيارات'), findsOneWidget);
    expect(find.textContaining('(1)'), findsOneWidget, reason: 'العدّ يبقى عدّ السيرفر');
  });
}
