import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/couriers/state/courier_stuck_cubit.dart';
import 'courier_stuck_page_golden_test.dart' show FakeStuckRepo;

void main() {
  test('التحميل بيملا orders، والإجراء الناجح بيرجّع (رسالة، false) ويعيد التحميل', () async {
    final repo = FakeStuckRepo();
    final c = CourierStuckCubit(repo: repo);
    expect(c.state.orders, isNotNull);
    final before = c.state.orders;
    final r = await c.closeOrder({'order_id': 'o2'});
    expect(r!.$2, false);
    expect(repo.calls, ['close o2']);
    expect(c.state.busy, false);
    expect(identical(c.state.orders, before), false);
    await c.close();
  });

  test('الفشل بيرجّع (نص الخطأ، true) ومبيعيدش التحميل', () async {
    final repo = FakeStuckRepo()..failWith = Exception('x');
    final c = CourierStuckCubit(repo: repo);
    final before = c.state.orders;
    final r = await c.failDecision({'order_id': 'o1'}, true);
    expect(r!.$2, true);
    expect(identical(c.state.orders, before), true);
    expect(c.state.busy, false);
    await c.close();
  });

  test('resetAttempts بيحدد الغرض من detail', () async {
    final repo = FakeStuckRepo();
    final c = CourierStuckCubit(repo: repo);
    await c.resetAttempts({'order_id': 'a', 'detail': 'delivery'});
    await c.resetAttempts({'order_id': 'b', 'detail': 'return'});
    await c.resetAttempts({'order_id': 'c', 'detail': 'x'});
    expect(repo.calls, ['reset a delivery', 'reset b return', 'reset c pickup']);
    await c.close();
  });

  test('المناديب المتاحين: نشيط ومتاح ومفيش طلب وغير المندوب الحالى', () async {
    final repo = FakeStuckRepo()
      ..couriers_ = [
        {'id': 'c1', 'is_active': true, 'is_available': true, 'current_order_id': null},
        {'id': 'c2', 'is_active': true, 'is_available': true, 'current_order_id': null},
        {'id': 'c3', 'is_active': false, 'is_available': true, 'current_order_id': null},
        {'id': 'c4', 'is_active': true, 'is_available': true, 'current_order_id': 'x'},
      ];
    final c = CourierStuckCubit(repo: repo);
    final l = await c.availableCouriers({'courier_id': 'c1'});
    expect(l.map((k) => k['id']), ['c2']);
    await c.close();
  });

  test('إجراء تانى أثناء الانشغال بيرجّع null', () async {
    final repo = FakeStuckRepo();
    final c = CourierStuckCubit(repo: repo);
    final f1 = c.closeOrder({'order_id': 'o1'});
    final f2 = c.closeOrder({'order_id': 'o1'});
    expect(await f2, isNull);
    await f1;
    expect(repo.calls.length, 1);
    await c.close();
  });
}
