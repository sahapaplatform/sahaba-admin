import 'package:sahaba_admin/features/payments/domain/payments_repo.dart';

/// fake مشترك لسجل المدفوعات: صفوف فيها دفعة تحت المراجعة، وبيسجّل كل استرداد.
class FakePaymentsRepo implements PaymentsRepo {
  FakePaymentsRepo({List<Map<String, dynamic>>? rows, this.reviewCount = 1})
    : rows = rows ?? kPaymentsSample;

  final List<Map<String, dynamic>> rows;

  /// عدّاد «تحتاج مراجعة» اللى السيرفر بيرجّعه (كل المنصة، مش المتجر المختار).
  final int reviewCount;

  final List<String> calls = [];

  /// فشل الاسترداد بس (التحميل بيفضل شغال عشان الشاشة ترسم الزرار).
  Object? failRefundWith;

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
    {'id': 'r1', 'name': 'مطعم النخيل'},
    {'id': 'r2', 'name': 'كافيه الشاطئ'},
  ];

  @override
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId}) async {
    calls.add('payments ${restaurantId ?? 'all'}');
    return (
      reviewCount: reviewCount,
      rows: rows.map((r) => Map<String, dynamic>.from(r)).toList(),
    );
  }

  /// جسم الرد اللي السيرفر بيرجّعه — التست بيغيّره عشان يشوف order_untouched.
  Map<String, dynamic> refundReply = const {'ok': true};

  @override
  Future<Map<String, dynamic>> refund(String id, {required String fundedBy}) async {
    calls.add('refund $id funded_by=$fundedBy');
    if (failRefundWith != null) throw failRefundWith!;
    return refundReply;
  }

  @override
  @override
  Future<PaymentsPageData> paymentsPage({int limit = 100, String? before, String? restaurantId}) async {
    final p = await payments(restaurantId: restaurantId);
    return PaymentsPageData(p.rows, reviewCount: p.reviewCount, hasMore: false);
  }

  @override
  void clearCache() => calls.add('clear');
}

/// أربع حالات: ناجحة، فاشلة، مستردة، وتحت المراجعة (مبلغ مختلف).
const kPaymentsSample = <Map<String, dynamic>>[
  {
    'id': 'p1',
    'order_number_snapshot': 1042,
    'restaurant_id': 'r1',
    'created_at': '2026-12-05T18:20:00Z',
    'payment_method': 'card',
    'amount': 275.5,
    'status': 'paid',
  },
  {
    'id': 'p2',
    'order_number_snapshot': 1043,
    'restaurant_id': 'r2',
    'created_at': '2026-12-05T19:05:00Z',
    'payment_method': 'wallet',
    'amount': 90,
    'status': 'failed',
    'failure_reason': 'customer_cancelled',
  },
  {
    'id': 'p3',
    'order_number_snapshot': 1044,
    'restaurant_id': 'r1',
    'created_at': '2026-12-06T09:15:00Z',
    'payment_method': 'card',
    'amount': 120,
    'status': 'refunded',
  },
  {
    'id': 'aa32',
    'order_number_snapshot': 990101,
    'restaurant_id': 'r2',
    'created_at': '2026-12-07T08:40:00Z',
    'payment_method': 'card',
    'amount': '100.00',
    'received_amount': '90',
    'received_currency': 'EGP',
    'status': 'under_review',
    'failure_reason': 'amount_mismatch',
  },
];
