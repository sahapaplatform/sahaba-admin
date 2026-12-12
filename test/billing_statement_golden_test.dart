import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/billing/domain/billing_statement_repo.dart';
import 'package:sahaba_admin/features/billing/presentation/billing_statement.dart';
import 'old_billing_statement.dart' show kStatementSample;
import 'test_fonts.dart';

const kStatementRestaurant = <String, dynamic>{'restaurant_id': 'r1', 'name': 'مطعم النخيل'};

/// نفس شكل `merchant_due` من `billing_summary_v2` (أرقام المتجر #11، شهر 2026-12):
/// مبيعات الأكل 530.50 ناقص مستقطعات 288.93 = صافي 241.57، وجوّه المستقطعات
/// رصيد إعلانات −80 (القيد اللي v1 ما كانش بيرجّعه).
const kMerchantDueSample = <String, dynamic>{
  'food_owed': 530.5,
  'deductions': 288.93,
  'cancel_trip_due': 0,
  'cancel_penalty_due': 0,
  'refund_food_due': 90.12,
  'ads_credit_due': -80,
  'net_to_merchant': 241.57,
  'payments_total': 0,
  'carried_total': 0,
  'net_after_payments': 241.57,
  'orders_counted': 42,
  'cases': {
    'partner_cash': {'food': 140, 'commission': 7, 'gateway': 0, 'adjustment': 0, 'net_to_merchant': 133, 'orders': 1},
    'regular_cash': {'food': 0, 'commission': 190.78, 'gateway': 0, 'adjustment': 57.6, 'net_to_merchant': -248.38, 'orders': 39},
    'regular_electronic': {'food': 220, 'commission': 11, 'gateway': 12.43, 'adjustment': 0, 'net_to_merchant': 196.57, 'orders': 2},
  },
  'other_charges': {'count': 4, 'total': -266.38},
};


/// نفس الرد بس برصيد مطابق لصافي `merchant_due` (زي رد الـAPI الحقيقي:
/// v1 كان بيرجّع −241.57 للمتجر #11). التعديل هنا مش في `FakeStatementRepo`
/// عشان اختبارات الـcubit بتقراها بالرصيد 970.
class ConsistentStatementRepo extends FakeStatementRepo {
  @override
  Future<Map<String, dynamic>> statement(String restaurantId) async {
    final base = await super.statement(restaurantId);
    return <String, dynamic>{...base, 'balance': -241.57};
  }
}

class FakeStatementRepo implements BillingStatementRepo {
  final List<String> calls = [];
  Object? failWith;
  @override
  Future<Map<String, dynamic>> statement(String restaurantId) async {
    calls.add('statement $restaurantId');
    // schema=v2: الرد بقى فيه merchant_due، والكارت بيعرض منه المكوّنات.
    return <String, dynamic>{
      ...Map<String, dynamic>.from(kStatementSample),
      'merchant_due': kMerchantDueSample,
    };
  }

  @override
  Future<void> record({
    required bool settle,
    required String restaurantId,
    required num amount,
    required String note,
  }) async {
    calls.add('${settle ? 'settle' : 'adjust'} $restaurantId $amount $note');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> settle({
    required String entryId,
    required String method,
    required String reference,
    String? paidAt,
  }) async {
    calls.add('settle-entry $entryId $method $reference ${paidAt ?? ''}');
    if (failWith != null) throw failWith!;
  }

  @override
  void clearCache() => calls.add('clear');
}

void main() {
  testWidgets('كشف حساب المتجر — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: BillingStatement(kStatementRestaurant, repo: ConsistentStatementRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/billing_statement.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
