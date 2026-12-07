import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/modifiers/domain/modifiers_repo.dart';
import 'package:sahaba_admin/features/modifiers/presentation/modifiers_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements ModifiersRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
        {'id': 'r2', 'number': 2, 'name': 'متجر تاني'},
      ];

  @override
  Future<ModifiersData> data(String restaurantId) async => const ModifiersData(
        [
          {'id': 'g1', 'name': 'إضافات البرجر', 'is_active': true},
          {'id': 'g2', 'name': 'درجة السواء', 'is_active': false},
        ],
        [
          {'id': 'o1', 'modifier_group_id': 'g1', 'name': 'جبنة شيدر', 'price': 10, 'is_active': true},
          {'id': 'o2', 'modifier_group_id': 'g1', 'name': 'بيكون', 'price': 15, 'is_active': false},
          {'id': 'o3', 'modifier_group_id': 'g2', 'name': 'ميديوم', 'price': 0, 'is_active': true},
        ],
      );

  @override
  void clearCache() {}

  @override
  Future<void> saveGroup({String? id, required String restaurantId, required Map<String, dynamic> body}) async {}

  @override
  Future<void> deleteGroup(String id) async {}

  @override
  Future<void> setGroupActive(String id, bool value) async {}

  @override
  Future<void> saveOption({String? id, required String restaurantId, required String groupId, required Map<String, dynamic> body}) async {}

  @override
  Future<void> deleteOption(String id) async {}

  @override
  Future<void> setOptionActive(String id, bool value) async {}
}

void main() {
  testWidgets('شاشة الإضافات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: ModifiersPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/modifiers_page.png'));
  });
}
