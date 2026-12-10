import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/couriers_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/couriers_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements CouriersRepo {
  @override
  Future<dynamic> list() async => {
        'enabled': true,
        'couriers': [
          {
            'id': 'c1',
            'courier_number': 12,
            'name': 'محمود سعيد',
            'phone': '01012345678',
            'is_active': true,
            'is_available': true,
            'delivered_count': 148,
            'last_location_at': '2026-12-07T09:12:00Z',
            'balance': {'order_money': 900.0, 'sahaba_fee': 120.0, 'courier_pay': 380.0, 'net': 250},
          },
          {
            'id': 'c2',
            'courier_number': 13,
            'name': 'أحمد فتحي',
            'phone': '01198765432',
            'is_active': true,
            'is_available': false,
            'current_order_id': 'o-9',
            'delivered_count': 61,
            'last_location_at': null,
          },
          {
            'id': 'c3',
            'courier_number': 14,
            'name': 'سيد كامل',
            'phone': '01234567890',
            'is_active': false,
            'delivered_count': 12,
          },
        ],
      };

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async => {'activation_code': '123456'};

  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}

  @override
  Future<String> newCode(String id) async => '654321';

  @override
  Future<Map<String, dynamic>> revokeSessions(String id) async =>
      {'courier': {'id': id, 'app_code_version': 2}};

  @override
  Future<void> setSystemEnabled(bool enabled) async {}

  @override

  Future<void> saveDocument(String id, Map<String, dynamic> body) async {}


  @override

  Future<void> removeDocument(String id, String type) async {}


  @override
  void clearCache() {}
}

void main() {
  testWidgets('شاشة المناديب — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(980, 900));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      // ساعة مثبّتة: «قبل 1 يوم» ما تتغيّرش مع التاريخ، فالـgolden يفضل ثابت.
      home: Scaffold(
        body: CouriersPage(
          repo: _FakeRepo(),
          clock: () => DateTime.utc(2026, 12, 8, 9, 12),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/couriers_page.png'));
  });
}
