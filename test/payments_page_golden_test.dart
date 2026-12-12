import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/payments/domain/payments_repo.dart';
import 'package:sahaba_admin/features/payments/presentation/payments_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements PaymentsRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
    {'id': 'r1', 'name': 'مطعم النخيل'},
    {'id': 'r2', 'name': 'كافيه الشاطئ'},
  ];

  @override
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId}) async => (
    reviewCount: 0,
    rows: [
      {
        'order_number_snapshot': 1042,
        'restaurant_id': 'r1',
        'created_at': '2026-12-05T18:20:00Z',
        'payment_method': 'card',
        'amount': 275.5,
        'status': 'paid',
      },
      {
        'order_number_snapshot': 1043,
        'restaurant_id': 'r2',
        'created_at': '2026-12-05T19:05:00Z',
        'payment_method': 'wallet',
        'amount': 90,
        'status': 'failed',
        'failure_reason': 'customer_cancelled',
      },
      {
        'order_number_snapshot': 1044,
        'restaurant_id': 'r1',
        'created_at': '2026-12-06T09:15:00Z',
        'payment_method': 'card',
        'amount': 120,
        'status': 'refunded',
      },
    ],
  );

  @override
  Future<Map<String, dynamic>> refund(String id, {required String fundedBy}) async =>
      const {'ok': true};

  @override
  @override
  Future<PaymentsPageData> paymentsPage({int limit = 100, String? before, String? restaurantId}) async {
    final p = await payments(restaurantId: restaurantId);
    return PaymentsPageData(p.rows, reviewCount: p.reviewCount, hasMore: false);
  }

  @override
  void clearCache() {}
}

void main() {
  testWidgets('سجل المدفوعات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(820, 720));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: PaymentsPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/payments_page.png'));
  });
}
