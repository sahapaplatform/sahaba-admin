import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/discounts/domain/discounts_repo.dart';
import 'package:sahaba_admin/features/discounts/presentation/discounts_page.dart';
import 'test_fonts.dart';

/// جولدن لحالة الصفوف: منتهي / لسه مبدأش / شغال / بدون تواريخ — بيتأكد إن
/// الشيب والتوجل المقفول شكلهم مقروء، وإن العلم المخزّن مش ظاهر كإنه شغال.
class _Fake implements DiscountsRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'name': 'مطعم النخيل', 'short_no': 12},
      ];

  @override
  Future<List<Map<String, dynamic>>> list() async => [
        {
          'id': 'd1',
          'restaurant_id': 'r1',
          'title': 'TEST خصم منتهي',
          'discount_type': 'percentage',
          'discount_value': 15,
          'menu_item_ids': '',
          'starts_at': '2026-11-01T00:00:00Z',
          'ends_at': '2026-11-29T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
        },
        {
          'id': 'd2',
          'restaurant_id': 'r1',
          'title': 'خصم داخل بعدين',
          'discount_type': 'percentage',
          'discount_value': 10,
          'menu_item_ids': '',
          'starts_at': '2026-12-20T00:00:00Z',
          'ends_at': '2026-12-31T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
        },
        {
          'id': 'd3',
          'restaurant_id': 'r1',
          'title': 'خصم شغال',
          'discount_type': 'percentage',
          'discount_value': 20,
          'menu_item_ids': '',
          'starts_at': '2026-12-01T00:00:00Z',
          'ends_at': '2026-12-31T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
        },
        {
          'id': 'd4',
          'restaurant_id': null,
          'title': 'خصم بدون تواريخ',
          'discount_type': 'fixed_amount',
          'discount_value': 10,
          'menu_item_ids': '',
          'starts_at': null,
          'ends_at': null,
          'is_active': true,
          'funded_by': 'platform',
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

void main() {
  testWidgets('الخصومات — حالة الصفوف ثابتة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1000, 560));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: DiscountsPage(
          repo: _Fake(),
          clock: () => DateTime.utc(2026, 12, 7, 12),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/offer_status.png'),
    );
  });
}
