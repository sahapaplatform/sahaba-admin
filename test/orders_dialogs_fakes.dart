import 'package:sahaba_admin/features/orders/domain/block_phone_repo.dart';
import 'package:sahaba_admin/features/orders/domain/blocked_phones_repo.dart';
import 'package:sahaba_admin/features/orders/domain/courier_box_repo.dart';
import 'package:sahaba_admin/features/orders/domain/order_status_repo.dart';

const kOrderSample = <String, dynamic>{
  'id': 'o1',
  'order_number': 1042,
  'status': 'pending',
  'customer_name': 'أحمد سامي',
  'customer_phone': '01000000000',
  'restaurant_id': 'r1',
  'order_type': 'delivery',
  'delivery_address': 'شارع الجيش',
  'building_number': '12',
  'floor_number': '3',
  'apartment_number': '8',
  'governorate_name_snapshot': 'الإسكندرية',
  'commission_amount': 20.25,
  'commission_base': 405.0,
  'customer_notes': 'من غير بصل',
  'payment_method': 'cash',
  'payment_status': 'pending',
  'created_at': '2026-12-07T09:15:00Z',
  'subtotal': 205,
  'delivery_fee': 35,
  'service_fee': 5,
  'coupon_discount': 5,
  'coupon_code_snapshot': 'HELLO',
  'total': 240,
  'items': [
    {'quantity': 2, 'name': 'برجر', 'variant': 'دبل', 'total_price': 160, 'modifiers': [{'name': 'جبنة'}], 'notes': 'مستوى متوسط'},
    {'quantity': 1, 'name': 'بطاطس', 'total_price': 45},
  ],
};

const kBlockedSample = <Map<String, dynamic>>[
  {'id': 'b1', 'phone': '01011111111', 'restaurant_id': 'r1', 'created_at': '2026-12-06T10:00:00Z'},
  {'id': 'b2', 'phone': '01022222222', 'restaurant_id': 'r2', 'created_at': '2026-12-05T18:30:00Z'},
];

const kRestaurantsSample = <Map<String, dynamic>>[
  {'id': 'r1', 'name': 'متجر أول'},
  {'id': 'r2', 'name': 'متجر تاني'},
];

class FakeCourierBoxRepo implements CourierBoxRepo {
  @override
  Future<dynamic> info(String orderId) async => {'by_sahaba': false};
  @override
  Future<List<Map<String, dynamic>>> couriers() async => [];
  @override
  Future<void> assign(String orderId, String courierId) async {}
  @override
  Future<void> unassign(String orderId) async {}
  @override
  Future<Map<String, dynamic>> reissueCodes(String orderId) async => {};
  @override
  Future<void> setDeliveryBy(String orderId, String deliveryBy, {String? reason}) async {}
  @override
  void clearCache() {}
}

class FakeBlockPhoneRepo implements BlockPhoneRepo {
  @override
  Future<List<Map<String, dynamic>>> blocked(String restaurantId) async => [];
  @override
  Future<void> block(String restaurantId, String phone) async {}
  @override
  Future<void> unblock(String blockId) async {}
}

class FakeOrderStatusRepo implements OrderStatusRepo {
  final List<String> calls = [];
  Object? failWith;
  @override
  Future<void> setStatus(String orderId, String status) async {
    calls.add('$orderId $status');
    if (failWith != null) throw failWith!;
  }
}

class FakeBlockedPhonesRepo implements BlockedPhonesRepo {
  final List<String> calls = [];
  Object? failWith;
  List<Map<String, dynamic>> rows = [...kBlockedSample];
  @override
  Future<List<Map<String, dynamic>>> list({String? restaurantId}) async {
    calls.add('list ${restaurantId ?? '-'}');
    return rows;
  }

  @override
  Future<void> unblock(String blockId) async {
    calls.add('unblock $blockId');
    if (failWith != null) throw failWith!;
  }
}

const kPlansSample = <Map<String, dynamic>>[
  {'id': 'p1', 'name': 'الأساسية', 'billing_type': 'flat_monthly', 'is_active': true, 'monthly_fee': 500, 'order_cap': 300},
  {'id': 'p2', 'name': 'نسبة', 'billing_type': 'percent', 'is_active': true, 'commission_pct': 8},
  {'id': 'p3', 'name': 'قديمة', 'billing_type': 'flat_plus_percent', 'is_active': false, 'monthly_fee': 200, 'commission_pct': 4},
];
