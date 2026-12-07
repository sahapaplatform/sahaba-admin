import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/store_types/domain/store_types_repo.dart';
import 'package:sahaba_admin/features/store_types/presentation/store_types_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements StoreTypesRepo {
  @override
  Future<List<Map<String, dynamic>>> list() async => [
        {'id': 't1', 'name_ar': 'مطاعم', 'name_en': 'Restaurants', 'color': '#0F6944', 'sort_order': 1, 'is_active': true},
        {'id': 't2', 'name_ar': 'ماركت', 'name_en': 'Market', 'color': '#B45309', 'sort_order': 2, 'is_active': true},
        {'id': 't3', 'name_ar': 'صيدلية', 'name_en': 'Pharmacy', 'color': '#1D4ED8', 'sort_order': 3, 'is_active': false},
      ];

  @override
  Future<Map<String, int>> restaurantCounts() async => {'t1': 42, 't2': 17, 't3': 5};

  @override
  Future<Map<String, int>> categoryCounts() async => {'t1': 9, 't2': 4};

  @override
  Future<void> setActive(String id, bool active) async {}

  @override
  Future<void> remove(String id) async {}

  @override
  Future<void> save({String? id, required Map<String, dynamic> body}) async {}

  @override
  Future<String> uploadImage(List<int> bytes, String ext) async => '';

  @override
  void clearCache() {}
}

void main() {
  testWidgets('شاشة التصنيفات الرئيسية — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 620));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: StoreTypesPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/store_types_page.png'));
  });
}
