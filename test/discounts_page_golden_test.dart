import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/discounts/domain/discounts_repo.dart';
import 'package:sahaba_admin/features/discounts/presentation/discounts_page.dart';

class _FakeRepo implements DiscountsRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'name': 'مطعم النخيل', 'short_no': 12},
        {'id': 'r2', 'name': 'كافيه الشاطئ', 'short_no': 34},
      ];

  @override
  Future<List<Map<String, dynamic>>> list() async => [
        {
          'id': 'd1',
          'restaurant_id': 'r1',
          'title': 'خصم الافتتاح',
          'discount_type': 'percentage',
          'discount_value': 15,
          'menu_item_ids': '',
          'starts_at': '2026-12-01T00:00:00Z',
          'ends_at': '2026-12-31T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
          'min_order_amount': 100,
          'max_discount_amount': 50,
        },
        {
          'id': 'd2',
          'restaurant_id': null,
          'title': 'خصم المنصة',
          'discount_type': 'fixed_amount',
          'discount_value': 10,
          'menu_item_ids': 'i1,i2',
          'starts_at': null,
          'ends_at': null,
          'is_active': false,
          'funded_by': 'platform',
          'min_order_amount': null,
          'max_discount_amount': null,
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> items(String restaurantId) async => [];

  @override
  Future<void> create(Map<String, dynamic> body) async {}

  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}

  @override
  Future<void> remove(String id) async {}

  @override
  void clearCache() {}
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('شاشة الخصومات — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(1000, 620));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: DiscountsPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/discounts_page.png'));
  });
}
