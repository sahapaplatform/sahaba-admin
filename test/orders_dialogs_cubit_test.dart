import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/orders/state/blocked_phones_cubit.dart';
import 'package:sahaba_admin/features/orders/state/order_dialog_cubit.dart';
import 'orders_dialogs_fakes.dart';

void main() {
  group('OrderDialogCubit', () {
    test('الإلغاء بيطلب سبب ومبيكلمش الـAPI', () async {
      final repo = FakeOrderStatusRepo();
      final c = OrderDialogCubit('o1', repo: repo);
      expect(await c.setStatus('cancelled'), isA<OrderCancelRequested>());
      expect(repo.calls, isEmpty);
      await c.close();
    });
    test('تغيير الحالة الناجح', () async {
      final repo = FakeOrderStatusRepo();
      final c = OrderDialogCubit('o1', repo: repo);
      expect(await c.setStatus('preparing'), isA<OrderStatusChanged>());
      expect(repo.calls, ['o1 preparing']);
      await c.close();
    });
    test('الفشل بيرجّع رسالة وبيفك الانشغال', () async {
      final repo = FakeOrderStatusRepo()..failWith = Exception('x');
      final c = OrderDialogCubit('o1', repo: repo);
      expect(await c.setStatus('preparing'), isA<OrderStatusFailed>());
      expect(c.state.busy, false);
      await c.close();
    });
  });

  group('BlockedPhonesCubit', () {
    test('بيحمّل بالمتجر المحدد', () async {
      final repo = FakeBlockedPhonesRepo();
      final c = BlockedPhonesCubit(restaurantId: 'r1', repo: repo);
      expect((await c.state.rows)!.length, 2);
      expect(repo.calls, ['list r1']);
      await c.close();
    });
    test('فك الحجب الناجح بيعيد التحميل', () async {
      final repo = FakeBlockedPhonesRepo();
      final c = BlockedPhonesCubit(repo: repo);
      final r = await c.unblock({'id': 'b1'});
      expect(r.$2, false);
      expect(repo.calls, ['list -', 'unblock b1', 'list -']);
      await c.close();
    });
    test('فك الحجب الفاشل بيرجّع خطأ ومبيعيدش التحميل', () async {
      final repo = FakeBlockedPhonesRepo()..failWith = Exception('x');
      final c = BlockedPhonesCubit(repo: repo);
      final r = await c.unblock({'id': 'b1'});
      expect(r.$2, true);
      expect(repo.calls, ['list -', 'unblock b1']);
      await c.close();
    });
  });
}
