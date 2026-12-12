import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/orders/presentation/cancel_reason.dart';

void main() {
  test('السبب بيتبعت باسم صاحبه', () {
    expect(cancelReasonText('merchant', ''), kCancelByMerchant);
    expect(cancelReasonText('platform', 'خطأ في التسعير'), '$kCancelByPlatform — خطأ في التسعير');
    expect(cancelReasons.length, 4);
    expect(cancelReasons.values,
        containsAll([kCancelByPlatform, kCancelByMerchant, kCancelByCourier, kCancelByCustomer]));
  });
}
