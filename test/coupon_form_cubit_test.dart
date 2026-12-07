import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/coupons/state/coupon_form_cubit.dart';

CouponFormInputs _i({String code = 'WELCOME20', String value = '20', String min = '150', String limit = ''}) =>
    CouponFormInputs(code: code, value: value, minOrder: min, limit: limit);

void main() {
  test('كوبون صحيح بيعدى التحقق وبيبني الجسم صح', () {
    final c = CouponFormCubit(src: {'restaurant_id': 'r1'});
    expect(c.validate(_i()), isNull);
    final b = c.body(_i(code: ' welcome20 '));
    expect(b['code'], 'WELCOME20');
    expect(b['discount_type'], 'percentage');
    expect(b['discount_value'], 20);
    expect(b['usage_limit'], isNull);
    expect(b['is_active'], true);
  });

  test('كود قصير أو نسبة أكبر من ١٠٠ أو متجر مش مختار = رسالة خطأ واحدة', () {
    final c = CouponFormCubit(src: {'restaurant_id': 'r1'});
    expect(c.validate(_i(code: 'A')), kCouponsInvalid);
    expect(c.validate(_i(value: '120')), kCouponsInvalid);
    expect(c.validate(_i(value: '0')), kCouponsInvalid);
    expect(c.validate(_i(limit: 'abc')), kCouponsInvalid);
    final noRid = CouponFormCubit();
    expect(noRid.validate(_i()), kCouponsInvalid);
  });

  test('المبلغ الثابت مش بيتقيد بـ١٠٠', () {
    final c = CouponFormCubit(src: {'restaurant_id': 'r1', 'discount_type': 'fixed_amount'});
    expect(c.validate(_i(value: '150')), isNull);
  });

  test('تاريخ الانتهاء بيتحول UTC في الجسم', () {
    final c = CouponFormCubit(src: {'restaurant_id': 'r1'});
    c.setExp(DateTime(2026, 12, 31, 23, 59));
    expect(c.body(_i())['expires_at'], DateTime(2026, 12, 31, 23, 59).toUtc().toIso8601String());
    c.setExp(null);
    expect(c.body(_i())['expires_at'], isNull);
  });
}
