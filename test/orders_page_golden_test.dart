import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/domain/orders_repo.dart';
import 'package:sahaba_admin/features/orders/presentation/orders_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements OrdersRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
        {'id': 'r2', 'number': 2, 'name': 'متجر تاني'},
      ];

  @override
  Future<List<Map<String, dynamic>>> orders({required int limit, String? restaurantId, String? status}) async => [
        {'id': 'o1', 'order_number': 1042, 'customer_name': 'أحمد سامي', 'status': 'pending', 'restaurant_id': 'r1', 'created_at': '2026-12-07T09:15:00Z', 'order_type': 'delivery', 'payment_method': 'cash', 'total': 240, 'governorate_name_snapshot': 'الإسكندرية'},
        {'id': 'o2', 'order_number': 1041, 'customer_name': 'منة الله', 'status': 'delivered', 'restaurant_id': 'r2', 'created_at': '2026-12-07T08:40:00Z', 'order_type': 'pickup', 'payment_method': 'card', 'total': 95, 'governorate_name_snapshot': 'القاهرة'},
      ];

  @override
  Future<OrdersPageData> ordersPage({required int limit, String? before, String? restaurantId, String? status}) async =>
      OrdersPageData(await orders(limit: limit, restaurantId: restaurantId, status: status));

  @override
  void clearCache() {}

  @override
  Future<void> setOrderStatus(String id, String status, {String? reason}) async {}
}

void main() {
  testWidgets('شاشة الطلبات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OrdersPage(repo: _FakeRepo(), autoRefresh: false)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/orders_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
