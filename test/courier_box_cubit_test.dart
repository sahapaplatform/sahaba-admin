import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/api_errors.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_labels.dart';
import 'package:sahaba_admin/features/orders/domain/courier_box_repo.dart';
import 'package:sahaba_admin/features/orders/state/courier_box_cubit.dart';

/// الويدجت نفسه بيجيب بياناته من الـAPI (مش من الكونستركتور)، فمينفعش له golden
/// من غير شبكة. بنغطى منطق الحالة هنا بدل كده.

CourierBoxCubit _build() {
  final c = CourierBoxCubit('order-1');
  // طلب البيانات الأول بيروح للشبكة؛ فى الاختبار بنمسك الخطأ عشان ميبقاش unhandled.
  c.state.future.catchError((Object _) => null);
  return c;
}

/// مندوبين وهميين: واحد فاضي، واحد معاه طلب، وواحد موقوف مالوش موقع.
List<Map<String, dynamic>> _couriers() => [
      {
        'id': 'c-busy',
        'courier_number': 3,
        'name': 'مشغول',
        'is_active': true,
        'is_available': true,
        'current_order_id': 'o-1',
        'last_location_at': '2026-12-09T03:00:00+00:00',
      },
      {
        'id': 'c-free',
        'courier_number': 1,
        'name': 'فاضي',
        'is_active': true,
        'is_available': true,
        'current_order_id': null,
        'last_location_at': '2026-12-07T23:47:27+00:00',
      },
      {
        'id': 'c-off',
        'courier_number': 5,
        'name': 'موقوف',
        'is_active': false,
        'is_available': true,
        'current_order_id': null,
        'last_location_at': null,
      },
    ];

class _FakeRepo implements CourierBoxRepo {
  _FakeRepo({this.rows = const [], this.failAssign = false, this.failWith});
  final List<Map<String, dynamic>> rows;
  final bool failAssign;
  final Object? failWith;
  String? assignedOrder;
  String? assignedCourier;

  @override
  Future<dynamic> info(String orderId) async =>
      {'by_sahaba': true, 'can_change': true, 'courier': null, 'offer': null};

  @override
  Future<List<Map<String, dynamic>>> couriers() async => rows;

  @override
  Future<void> assign(String orderId, String courierId) async {
    if (failWith != null) throw failWith!;
    if (failAssign) throw Exception('boom');
    assignedOrder = orderId;
    assignedCourier = courierId;
  }

  @override
  Future<void> unassign(String orderId) async {}

  @override
  Future<Map<String, dynamic>> reissueCodes(String orderId) async => <String, dynamic>{};

  @override
  Future<void> setDeliveryBy(String orderId, String deliveryBy, {String? reason}) async {}

  @override
  void clearCache() {}
}

void main() {
  blocTest<CourierBoxCubit, CourierBoxState>('فتح وقفل خريطة المندوب',
      build: _build,
      act: (c) => c.toggleMap(),
      expect: () => [isA<CourierBoxState>().having((s) => s.showMap, 'showMap', true)]);

  blocTest<CourierBoxCubit, CourierBoxState>('تأكيد السحب وتراجعه',
      build: _build,
      act: (c) async {
        c.startRemove();
        c.cancelRemove();
      },
      expect: () => [
        isA<CourierBoxState>().having((s) => s.confirmRemove, 'confirmRemove', true),
        isA<CourierBoxState>().having((s) => s.confirmRemove, 'confirmRemove', false),
      ]);

  blocTest<CourierBoxCubit, CourierBoxState>('تأكيد إعادة الأكواد وتراجعه',
      build: _build,
      act: (c) async {
        c.startCodes();
        c.cancelCodes();
      },
      expect: () => [
        isA<CourierBoxState>().having((s) => s.confirmCodes, 'confirmCodes', true),
        isA<CourierBoxState>().having((s) => s.confirmCodes, 'confirmCodes', false),
      ]);

  blocTest<CourierBoxCubit, CourierBoxState>('اختيار مندوب من القائمة',
      build: _build,
      act: (c) => c.setPick('c-9'),
      expect: () => [isA<CourierBoxState>().having((s) => s.pick, 'pick', 'c-9')]);

  blocTest<CourierBoxCubit, CourierBoxState>(
    'قائمة الإسناد بتعرض كل المفعّلين: الفاضي الأول والمشغول بعده',
    build: () => CourierBoxCubit('order-1', repo: _FakeRepo(rows: _couriers())),
    act: (c) async {
      await c.assign(null);
    },
    expect: () => [
      isA<CourierBoxState>()
          .having((s) => s.picker?.length, 'picker length', 2)
          .having((s) => s.picker?.first['id'], 'first', 'c-free')
          .having((s) => s.picker?.last['id'], 'last', 'c-busy'),
    ],
  );

  test('لو مفيش ولا مندوب مفعّل بترجع رسالة واضحة', () async {
    final c = CourierBoxCubit('order-1', repo: _FakeRepo());
    final r = await c.assign(null);
    expect(r?.$1, kNoActiveCourier);
    expect(r?.$2, true);
    expect(c.state.picker, isNull);
    await c.close();
  });

  test('الإسناد بيبعت الطلب للسيرفر بالمندوب المختار', () async {
    final fake = _FakeRepo(rows: _couriers());
    final c = CourierBoxCubit('order-1', repo: fake);
    await c.assign(null);
    final r = await c.doAssign('c-free');
    expect(r?.$2, false);
    expect(fake.assignedOrder, 'order-1');
    expect(fake.assignedCourier, 'c-free');
    await c.close();
  });

  test('رفض السيرفر بيرجع رسالة خطأ مش نجاح', () async {
    final c = CourierBoxCubit('order-1', repo: _FakeRepo(rows: _couriers(), failAssign: true));
    final r = await c.doAssign('c-free');
    expect(r?.$2, true);
    await c.close();
  });

  test('سطر حالة المندوب بيقول متاح ولا مشغول وآخر موقع', () {
    final now = DateTime.parse('2026-12-09T04:00:00+00:00');
    final free = courierPickerLabel(_couriers()[1], now: now);
    expect(free, contains(kAvailable));
    expect(free, contains('قبل 1 يوم'));
    final busy = courierPickerLabel(_couriers()[0], now: now);
    expect(busy, contains(kBusyWithOrder));
    final off = courierPickerLabel(_couriers()[2], now: now);
    expect(off, contains(kNoLocationYet));
  });

  // صف 8118: رفض السيرفر في الإسناد اليدوي بيتعرض بنصه هو في الصندوق، مش برسالة عامة.
  test('رفض السيرفر في الإسناد بيتفضل مكتوب في الصندوق', () async {
    final fake = _FakeRepo(rows: _couriers(), failWith: ApiException('COURIER_BUSY', 409));
    final c = CourierBoxCubit('order-1', repo: fake);
    final r = await c.doAssign('c-free');
    expect(r?.$2, isTrue);
    expect(c.state.assignError, kApiErrorsAr['COURIER_BUSY']);
    expect(c.state.assignError, isNot(kUnexpectedError));
    await c.close();
  });

  // صف 8118: أسباب «مفيش مندوب» من عقد الـAPI، وأي كود تاني بيتجاهل.
  test('كل أكواد no_courier_reason ليها نص عربي', () {
    for (final code in [
      'stale_location',
      'out_of_range',
      'low_accuracy',
      'courier_debt',
      'no_online_couriers',
      'delivery_by_not_sahaba',
      'not_eligible',
    ]) {
      expect(courierNoReasonAr[code], isNotNull, reason: code);
    }
    expect(courierNoReasonAr['code_unknown'], isNull);
  });
}
