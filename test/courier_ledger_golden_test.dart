import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_ledger_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_ledger.dart';
import 'test_fonts.dart';

class _FakeRepo implements CourierLedgerRepo {
  static const num net = 250;

  @override
  Future<dynamic> ledger(String courierId) async => {
        'balance': {'order_money': 900.0, 'sahaba_fee': 120.0, 'courier_pay': 380.0, 'net': net},
        'entries': [
          {'entry_type': 'float', 'bucket': 'order_money', 'amount': 500, 'created_at': '2026-12-01T10:00:00Z', 'note': 'عهدة بداية الأسبوع'},
          {'entry_type': 'collected_food', 'bucket': 'order_money', 'amount': 275.5, 'order_number': 1042, 'created_at': '2026-12-02T14:30:00Z', 'note': ''},
          {'entry_type': 'collected_fees', 'bucket': 'sahaba_fee', 'amount': 60, 'order_number': 1042, 'created_at': '2026-12-02T14:30:00Z', 'note': ''},
          {'entry_type': 'settlement_received', 'bucket': 'order_money', 'amount': -300, 'created_at': '2026-12-03T09:15:00Z', 'note': 'استلمت منه الكاش'},
          {'entry_type': 'adjustment', 'bucket': 'courier_pay', 'amount': -25, 'created_at': '2026-12-04T18:45:00Z', 'note': 'خصم فرق توصيل'},
        ],
      };

  @override
  Future<void> addEntry(String courierId, {required String type, required num amount, required String reason, required String reference}) async {}

  @override
  void clearCache() {}
}

void main() {
  testWidgets('نافذة عهدة المندوب — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(860, 700));
    final courier = <String, dynamic>{'id': 'c1', 'name': 'محمود سعيد'};
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showCourierLedger(context, courier, repo: _FakeRepo()),
              child: const Text('فتح العهدة'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('فتح العهدة'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/courier_ledger.png'));
  });
}
