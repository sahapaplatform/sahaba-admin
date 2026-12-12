import '../../../core/core.dart';

/// أسباب الإلغاء المتاحة للمشرف — «مين اللي غلط». الاسترداد بيتم على اللي غلط،
/// والسيرفر بيرفض الاسترداد من غير سبب (`REFUND_REASON_REQUIRED`)، فالقائمة
/// دي إجبارية قبل ما زرار الإلغاء يشتغل.
const cancelReasons = <String, String>{
  'platform': kCancelByPlatform,
  'merchant': kCancelByMerchant,
  'courier': kCancelByCourier,
  'customer': kCancelByCustomer,
};

/// نص السبب اللي بيتبعت للسيرفر: التسمية، وبعدها التفاصيل لو اتكتبت.
String cancelReasonText(String? who, String note) =>
    [cancelReasons[who], note.trim()].where((e) => e != null && e.isNotEmpty).join(' — ');
