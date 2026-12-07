import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/billing/state/billing_statement_cubit.dart';
import 'billing_statement_golden_test.dart' show FakeStatementRepo;

void main() {
  test('بيحمّل الكشف بعد مسح الكاش', () async {
    final repo = FakeStatementRepo();
    final c = BillingStatementCubit(restaurantId: 'r1', repo: repo);
    expect((await c.state.data)!['balance'], 970.0);
    expect(repo.calls, ['clear', 'statement r1']);
    await c.close();
  });

  test('تسجيل دفعة ناجح بيرجّع (رسالة، false) وبيعيد التحميل', () async {
    final repo = FakeStatementRepo();
    final c = BillingStatementCubit(restaurantId: 'r1', repo: repo);
    final r = await c.record(settle: true, amount: 500, note: 'تحويل');
    expect(r.$2, false);
    expect(repo.calls, ['clear', 'statement r1', 'settle r1 500 تحويل', 'clear', 'statement r1']);
    await c.close();
  });

  test('تسوية فاشلة بترجّع خطأ ومبتعيدش التحميل', () async {
    final repo = FakeStatementRepo()..failWith = Exception('x');
    final c = BillingStatementCubit(restaurantId: 'r1', repo: repo);
    final r = await c.record(settle: false, amount: 50, note: 'تعديل');
    expect(r.$2, true);
    expect(repo.calls, ['clear', 'statement r1', 'adjust r1 50 تعديل']);
    await c.close();
  });
}
