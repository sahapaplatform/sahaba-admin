import 'package:sahaba_admin/features/ads/domain/ads_requests_repo.dart';

/// طلبات إعلانات للاختبار: نفس شكل GET admin/ads/campaigns?status=pending.
const kAdsRequestsSample = <Map<String, dynamic>>[
  {
    'id': 'c1',
    'restaurant_id': 'r1',
    'restaurant_name': 'مطعم النخيل',
    'category_id': 'cat1',
    'category_name': 'مشويات',
    'days_purchased': 5,
    'days_used': 0,
    'daily_price': '15.00',
    'total_amount': '75.00',
    'status': 'pending',
    'created_at': '2026-12-07T09:10:00Z',
  },
  {
    'id': 'c2',
    'restaurant_id': 'r2',
    'restaurant_name': 'كافيه الشاطئ',
    'category_id': null,
    'category_name': null,
    'days_purchased': 3,
    'days_used': 0,
    'total_amount': '45.00',
    'status': 'pending',
    'request_note': 'عايزين نبدأ الجمعة',
    'created_at': '2026-12-07T08:00:00Z',
  },
];

class FakeAdsRequestsRepo implements AdsRequestsRepo {
  List<Map<String, dynamic>> pending_ = kAdsRequestsSample;
  final List<String> calls = [];

  /// خطأ بيرجع من أى كتابة (مثلاً الـroute لسه مش منشور).
  Object? failWith;

  @override
  Future<List<Map<String, dynamic>>> pending() async {
    calls.add('pending');
    return pending_;
  }

  @override
  Future<void> approve({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) async {
    calls.add('approve $campaignId $amount $ref ${paidOn ?? ''}');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> reject({
    required String campaignId,
    String reason = '',
  }) async {
    calls.add('reject $campaignId [$reason]');
    if (failWith != null) throw failWith!;
  }
}
