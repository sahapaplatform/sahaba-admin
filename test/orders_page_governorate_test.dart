import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/domain/orders_repo.dart';
import 'package:sahaba_admin/features/orders/presentation/orders_page.dart';

class _FakeRepo implements OrdersRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
      ];

  @override
  Future<List<Map<String, dynamic>>> orders({required int limit, String? restaurantId, String? status}) async => [
        {'id': 'o1', 'order_number': 1042, 'customer_name': 'أحمد سامي', 'status': 'pending', 'restaurant_id': 'r1', 'created_at': '2026-12-07T09:15:00Z', 'order_type': 'delivery', 'payment_method': 'cash', 'total': 240, 'governorate_name_snapshot': 'الإسكندرية'},
        {'id': 'o2', 'order_number': 1041, 'customer_name': 'منة الله', 'status': 'delivered', 'restaurant_id': 'r1', 'created_at': '2026-12-07T08:40:00Z', 'order_type': 'pickup', 'payment_method': 'card', 'total': 95},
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
  testWidgets('قايمة الطلبات بتعرض المحافظة، و«—» لو الطلب القديم ملهوش snapshot', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1100, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OrdersPage(repo: _FakeRepo(), autoRefresh: false)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // المحافظة اللي اتسجلت وقت الطلب بتظهر في القايمة نفسها، مش في التفاصيل بس.
    expect(find.textContaining('الإسكندرية'), findsOneWidget);
    // طلب قديم ملهوش snapshot (قبل الترحيل): شرطة قصيرة بدل ما السطر يفضل فاضي.
    expect(find.textContaining('—'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });
}
