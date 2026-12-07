/// Arabic messages for API error codes returned by the backend.
const kApiErrorsAr = <String, String>{
    'LEDGER_IMMUTABLE': 'حركات العهدة مبتتعدلش ولا بتتمسح، سجّل حركة تصحيح',
    'INVALID_STATUS_TRANSITION': 'حالة الطلب مش بتسمح بالعملية دي',
    'COURIER_BUSY': 'المندوب معاه طلب شغال دلوقتي',
    'COURIER_HAS_ORDER': 'المندوب معاه طلب شغال: اقفل الطلب الأول قبل الإيقاف',
    'TOO_MANY_ATTEMPTS': 'اتقفل بعد محاولات كتير',
    'UNAUTHENTICATED': 'انتهت الجلسة، سجّل الدخول من جديد',
    'FORBIDDEN': 'الحساب ده مش أدمن',
    'MFA_REQUIRED': 'لازم تدخل كود التحقق بخطوتين قبل ما تكمّل',
    'MFA_CODE_WRONG': 'الكود غلط أو انتهت صلاحيته، جرّب الكود الجديد من التطبيق',
    'MFA_FAILED': 'مشكلة فى التحقق بخطوتين، جرّب تانى',
    'MFA_NEEDED': 'الحساب عليه تحقق بخطوتين، اكتب كود التطبيق عشان نكمّل',
    'SERVER_ERROR': 'مشكلة فى السيرفر مش فى اللينك، جرّب تانى بعد شوية',
    'INVALID_REQUEST': 'البيانات غير صحيحة',
    'NOT_FOUND': 'مش موجود',
    'ORDER_NOT_FOUND': 'الطلب مش موجود',
    'RATE_LIMITED': 'طلبات كتيرة على إرسال الإيميلات، استنى شوية وجرّب تانى.\nممكن يكون اللينك وصلك خلاص — بص على بريدك (والبريد العشوائى كمان).',
    'invalid_credentials': 'الإيميل أو كلمة السر غلط',
    'network': 'مفيش اتصال بالسيرفر',
    'SEND_FAILED': 'تعذّر إرسال الإيميل، جرّب تانى بعد شوية',
    'UPLOAD_FAILED': 'فشل رفع الصورة',
    'CATEGORY_NEEDS_IMAGE_OR_TEXT': 'لازم صورة أو اسم عرض واحد على الأقل',
    'STORAGE_ERROR': 'مشكلة في تخزين الصور',
    'CONFLICT': 'القيمة دي موجودة قبل كده (الكود أو الرابط مكرر)',
    'RESTAURANT_CLOSED': 'المتجر مقفول دلوقتي حسب مواعيد العمل',
    'PAYMENT_METHOD_UNAVAILABLE': 'طريقة الدفع دي مقفولة للمتجر ده',
    'AT_LEAST_ONE_PAYMENT_METHOD': 'لازم طريقة دفع واحدة على الأقل تفضل مفعّلة',
    'INVALID_COUPON': 'الكوبون غير صالح',
    'RESTAURANT_HAS_ORDERS': 'المتجر عليه طلبات، فمينفعش يتمسح نهائي. استخدم الأرشفة.',
    'RESTAURANT_HAS_HISTORY': 'المتجر عليه سجل اشتراكات، فمينفعش يتمسح نهائي. استخدم الأرشفة.',
    'RESTAURANT_HAS_PAYMENTS': 'المتجر عليه مدفوعات، فمينفعش يتمسح نهائي. استخدم الأرشفة.',
    'NOT_ASSIGNED': 'الطلب مش مع المندوب ده دلوقتي',
    'RESET_LINK_EXPIRED': 'اللينك ده منتهي أو اتستخدم قبل كده، اطلب لينك جديد',
    'WEAK_PASSWORD': 'كلمة السر لازم تكون 12 حرف على الأقل',
    'SAME_PASSWORD': 'كلمة السر الجديدة لازم تكون مختلفة عن القديمة',
    'AREA_IN_USE': 'المنطقة مستخدمة في مناطق توصيل، امسحها من هناك الأول.',
    'REFERENCED_OR_MISSING': 'فيه بيانات مربوطة بالسجل ده، اتعامل معاها الأول.',
    'PLAN_LIMIT_ITEMS': 'الباقة الحالية للمتجر وصلت لأقصى عدد منتجات. غيّر الباقة أو زوّد الحد من صفحة الخطط.',
    'SETTLEMENT_EXCEEDS_BALANCE': 'مبلغ التسوية أكبر من المستحق على المتجر',
    'STORE_TYPE_IN_USE': 'النوع ده عليه متاجر أو تصنيفات، انقلهم لنوع تاني الأول',
    'STORE_TYPE_MISMATCH': 'التصنيف ده تابع لتصنيف رئيسي مختلف، اختار تصنيف من نفس التصنيف الرئيسي',
    'FAILURE_PATH_REQUIRED': 'المندوب استلم الطلب خلاص، فمينفعش يتقفل من هنا. لو الطلب فشل: «موافقة على الفشل» الأول، ولما المتجر يستلم المرتجع يتقفل لوحده.',
};

/// «استنى ٤٥ ثانية» / «استنى ٣ دقايق»: the exact wait the server asks for before
/// another email can be sent, so the screen never leaves the admin guessing.
String rateLimitText(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final String wait;
  if (s < 60) {
    wait = s <= 1 ? 'ثانية واحدة' : '$s ثانية';
  } else if (s < 120) {
    wait = 'دقيقة';
  } else if (s < 600) {
    wait = '${(s / 60).ceil()} دقايق';
  } else {
    wait = '${(s / 60).ceil()} دقيقة';
  }
  return 'استنى $wait وجرّب تانى.\nممكن يكون اللينك وصلك خلاص — بص على بريدك (والبريد العشوائى كمان).';
}
