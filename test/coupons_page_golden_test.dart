import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/coupons/domain/coupons_repo.dart';
import 'package:sahaba_admin/features/coupons/presentation/coupons_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements CouponsRepo {
  @override
  Future<List<Map<String, dynamic>>> list({String? restaurantId}) async => [
        {
          'id': 'p1',
          'restaurant_id': 'r1',
          'code': 'WELCOME20',
          'discount_type': 'percentage',
          'discount_value': 20,
          'min_order_amount': 150,
          'usage_count': 34,
          'usage_limit': 100,
          'expires_at': '2026-12-31T23:59:00Z',
          'is_active': true,
        },
        {
          'id': 'p2',
          'restaurant_id': 'r2',
          'code': 'BURGER50',
          'discount_type': 'fixed_amount',
          'discount_value': 50,
          'min_order_amount': 250,
          'usage_count': 7,
          'usage_limit': null,
          'expires_at': null,
          'is_active': false,
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 4, 'name': 'برجر هاوس'},
        {'id': 'r2', 'number': 9, 'name': 'كشري التحرير'},
      ];

  @override
  Future<void> create(Map<String, dynamic> body) async {}

  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}

  @override
  Future<void> setActive(String id, bool active) async {}

  @override
  Future<void> remove(String id) async {}

  @override
  void clearCache() {}
}

void main() {
  testWidgets('شاشة الكوبونات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1000, 520));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: CouponsPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/coupons_page.png'));
  });
}
