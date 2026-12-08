import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/api_errors.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';

/// كل كود السيرفر بيقدر يرجّعه لازم يكون له نص عربي في الخريطة، وإلا الأدمن
/// بيشوف «حصل خطأ غير متوقع (كود X)» على شاشة فلوس.
/// القايمة متولّدة من `supabase/functions/api` (`new ApiError(...)` +
/// `error: "..."` + مفاتيح `DB_CODES`). لو اتضاف كود جديد هناك، ضيفه هنا
/// وفي `kApiErrorsAr` — التيست ده هو اللي بيمسك النسيان.
const _serverCodes = <String>[
  'ACCOUNT_DUE',
  'ACCOUNT_EXPIRED',
  'ACTIVE_CAMPAIGN_EXISTS',
  'ADDRESS_LOCKED',
  'ADJUSTMENT_REASON_REQUIRED',
  'ADJUSTMENT_REFERENCE_REQUIRED',
  'ADMIN_ONLY_FIELD',
  'ADS_AMOUNT_MISMATCH',
  'ADS_BALANCE_EXCEEDED',
  'ADS_MIN_DAYS',
  'ADS_NOT_ENABLED',
  'ADS_RECORD_IMMUTABLE',
  'ALREADY_PAID',
  'AREA_IN_USE',
  'AT_LEAST_ONE_PAYMENT_METHOD',
  'AUDIT_UNAVAILABLE',
  'BAD_ENDPOINT',
  'CAMPAIGN_NOT_FOUND',
  'CAMPAIGN_NOT_PENDING',
  'CARRY_ALREADY_EXISTS',
  'CASH_COLLECT_RETIRED',
  'CATEGORY_NEEDS_IMAGE_OR_TEXT',
  'CATEGORY_NOT_FOR_STORE',
  'CATEGORY_NOT_FOUND',
  'CLOSURE_REASON_REQUIRED',
  'CODE_EXPIRED',
  'CONFLICT',
  'COUPON_ALREADY_USED',
  'COUPON_LIMIT_REACHED',
  'COURIER_BUSY',
  'COURIER_HAS_ORDER',
  'COURIER_PAY_MAX_BELOW_MISSING',
  'COURIER_PAY_MISSING_ABOVE_MAX',
  'FAILURE_PATH_REQUIRED',
  'FINISH_ORDER_FIRST',
  'FORBIDDEN',
  'FUNDED_BY_REQUIRED',
  'GOVERNORATE_CLOSED',
  'GOVERNORATE_NOT_SET',
  'IDEMPOTENCY_CONFLICT',
  'IDEMPOTENCY_KEY_REQUIRED',
  'INTERNAL',
  'INVALID_AMOUNT',
  'INVALID_CLOSURE_OUTCOME',
  'INVALID_CODE',
  'INVALID_COUPON',
  'INVALID_DELIVERY_POINT',
  'INVALID_JSON',
  'INVALID_MAP_LINK',
  'INVALID_POLYGON',
  'INVALID_REQUEST',
  'INVALID_SIGNATURE',
  'INVALID_STATUS_TRANSITION',
  'INVALID_WALLET_PHONE',
  'ITEM_UNAVAILABLE',
  'LEDGER_IMMUTABLE',
  'LOCATION_REJECTED',
  'LOCATION_REQUIRED',
  'MERCHANT_DEBT_LIMIT',
  'MFA_REQUIRED',
  'MIN_ORDER_NOT_MET',
  'NOT_ADMIN',
  'NOT_ARRIVED',
  'NOT_ASSIGNED',
  'NOT_CHANGEABLE',
  'NOT_FOUND',
  'NOT_PAYABLE',
  'NOT_PICKED_UP',
  'ORDER_NOT_FOUND',
  'OUT_OF_RANGE',
  'OUT_OF_SERVICE_ZONE',
  'OVERRIDE_REASON_REQUIRED',
  'PAYLOAD_TOO_LARGE',
  'PAYMENT_ALREADY_STARTING',
  'PAYMENT_DIRECTION_INVALID',
  'PAYMENT_DIRECTION_REQUIRED',
  'PAYMENT_METHOD_UNAVAILABLE',
  'PAYMENT_NOT_FOUND',
  'PAYMENT_PROVIDER_ERROR',
  'PAYMENT_REFERENCE_DUPLICATE',
  'PHONE_BLOCKED',
  'PICKUP_CODE_INVALID',
  'PICKUP_CODE_REQUIRED',
  'PICKUP_DONE',
  'PLAN_LIMIT_ITEMS',
  'PLATFORM_DISCOUNT',
  'PRICE_CHANGED',
  'PRICE_NOT_CONFIGURED',
  'PROVIDER_REFUND_FAILED',
  'QUEUE_NOT_FOUND',
  'QUOTE_REQUIRED',
  'RATE_LIMITED',
  'REALTIME_UNAVAILABLE',
  'REASON_REQUIRED',
  'REFERENCED_OR_MISSING',
  'REFUND_ALREADY_PENDING',
  'REFUND_ALREADY_REQUESTED',
  'REF_REQUIRED',
  'RESTAURANT_CLOSED',
  'RESTAURANT_HAS_HISTORY',
  'RESTAURANT_HAS_ORDERS',
  'RESTAURANT_HAS_PAYMENTS',
  'RESTAURANT_NOT_FOUND',
  'RESTAURANT_UNAVAILABLE',
  'SCHEMA_MISMATCH',
  'SETTLEMENT_EXCEEDS_BALANCE',
  'SETTLEMENT_NOTHING_DUE',
  'SLUG_TAKEN',
  'STORAGE_ERROR',
  'STORE_ACCOUNTS_HIDDEN',
  'STORE_DEACTIVATED',
  'STORE_HAS_DUES',
  'STORE_NOT_ACCEPTING',
  'STORE_SUBSCRIPTION_HIDDEN',
  'STORE_TYPE_IN_USE',
  'STORE_TYPE_MISMATCH',
  'TOO_FAR',
  'TOO_LATE',
  'TOO_MANY_ATTEMPTS',
  'TOO_MANY_PAYMENT_ATTEMPTS',
  'UNAUTHENTICATED',
  'UNKNOWN_SETTING',
  'UPSTREAM_TIMEOUT',
  'WEEK_MUST_START_SATURDAY',
  'WRONG_APP_CODE',
];

void main() {
  test('كل كود سيرفر ليه رسالة عربي في الخريطة', () {
    final missing = _serverCodes.where((c) => !kApiErrorsAr.containsKey(c)).toList();
    expect(missing, isEmpty, reason: 'أكواد ناقصة من kApiErrorsAr: $missing');
  });

  test('مفيش نص فاضي ولا كود إنجليزي جوه الرسالة', () {
    kApiErrorsAr.forEach((code, text) {
      expect(text.trim(), isNotEmpty, reason: code);
      expect(RegExp(r'[A-Za-z]{4,}').hasMatch(text), isFalse, reason: '$code -> $text');
    });
  });

  test('رسالة السيرفر العربي بتغلب الكود', () {
    final e = ApiException('CODE_NOT_IN_MAP', 400, hint: 'رسالة السيرفر العربية');
    expect(e.message, 'رسالة السيرفر العربية');
    final f = ApiException('CODE_NOT_IN_MAP', 400);
    expect(f.message.contains('كود CODE_NOT_IN_MAP'), isTrue);
  });
}
