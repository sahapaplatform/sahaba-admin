import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/menu/domain/menu_repo.dart';
import 'package:sahaba_admin/features/menu/presentation/menu_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements MenuRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
        {'id': 'r2', 'number': 2, 'name': 'متجر تاني'},
      ];

  @override
  Future<MenuData> menu(String restaurantId) async => MenuData(
        [
          {'id': 'c1', 'name': 'برجر', 'is_active': true},
          {'id': 'c2', 'name': 'مشروبات', 'is_active': false},
        ],
        [
          {'id': 'i1', 'category_id': 'c1', 'name': 'تشيز برجر', 'description': 'لحم + جبنة شيدر', 'pricing_mode': 'single', 'base_price': 90, 'is_available': true},
          {'id': 'i2', 'category_id': 'c1', 'name': 'دبل برجر', 'pricing_mode': 'variants', 'is_available': false},
          {'id': 'i3', 'category_id': 'c2', 'name': 'بيبسي', 'pricing_mode': 'single', 'base_price': 20, 'is_available': true},
        ],
        [
          {'id': 'v1', 'menu_item_id': 'i2', 'variant_name': 'وسط', 'price': 120, 'is_available': true},
          {'id': 'v2', 'menu_item_id': 'i2', 'variant_name': 'كبير', 'price': 150, 'is_available': false},
        ],
        [
          {'id': 'g1', 'name': 'إضافات'},
        ],
      );

  @override
  void clearCache() {}

  @override
  Future<void> saveCategory({String? id, required String restaurantId, required Map<String, dynamic> body}) async {}

  @override
  Future<void> deleteCategory(String id) async {}

  @override
  Future<void> saveItem({String? id, required String restaurantId, required String categoryId, required Map<String, dynamic> body}) async {}

  @override
  Future<void> deleteItem(String id) async {}

  @override
  Future<void> setItemAvailable(String id, bool value) async {}

  @override
  Future<void> saveVariant({String? id, required String restaurantId, required String itemId, required Map<String, dynamic> body}) async {}

  @override
  Future<void> deleteVariant(String id) async {}

  @override
  Future<void> setVariantAvailable(String id, bool value) async {}

  @override
  Future<Set<String>> itemGroupLinks(String itemId) async => {};

  @override
  Future<void> linkGroup(String itemId, String groupId) async {}

  @override
  Future<void> unlinkGroup(String itemId, String groupId) async {}
}

void main() {
  testWidgets('شاشة المنيو — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 760));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: MenuPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/menu_page.png'));
  });
}
