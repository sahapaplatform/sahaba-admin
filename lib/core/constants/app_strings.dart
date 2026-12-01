const orderStatuses = [
  'new',
  'confirmed',
  'preparing',
  'ready',
  'out_for_delivery',
  'delivered',
  'cancelled',
];

const statusAr = {
  'new': 'جديد',
  'confirmed': 'تم التأكيد',
  'preparing': 'جاري التحضير',
  'ready': 'جاهز',
  'out_for_delivery': 'في الطريق',
  'delivered': 'تم التسليم',
  'cancelled': 'ملغي',
};

const payMethodAr = {'cash': 'كاش', 'card': 'كارت', 'wallet': 'محفظة'};
const payStatusAr = {
  'paid': 'مدفوع',
  'pending': 'في الانتظار',
  'unpaid': 'غير مدفوع',
  'failed': 'فشل',
  'refunded': 'مسترد',
};


// Blocked phone numbers (a restaurant can stop a number from ordering).
const blockPhoneTitle = 'حظر الرقم';
const blockPhoneBtn = 'حظر الرقم من الطلب عند المتجر';
const unblockPhoneBtn = 'فك الحظر';
const blockedPhonesTitle = 'الأرقام المحظورة';
const blockedPhonesEmpty = 'مفيش أرقام محظورة';
const blockPhoneConfirm = 'الرقم ده مش هيقدر يطلب من المتجر ده تاني. تكمل؟';
const phoneBlockedDone = 'الرقم اتحظر';
const phoneUnblockedDone = 'الحظر اتفك';
const blockedBadge = 'محظور';
