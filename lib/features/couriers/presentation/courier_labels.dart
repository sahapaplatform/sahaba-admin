import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

/// أسماء أنواع حركات العهدة والصناديق بالعربي (مصدر واحد لكل شاشات المناديب).
const kEntryTypeAr = <String, String>{
  'paid_to_store': kPaidStoreOnPickup,
  'collected_food': kCollectFoodCash,
  'collected_fees': kCollectDeliveryAndService,
  'courier_pay': kNavCourierPay,
  'store_refund': kStoreRefundedFood,
  'float': kOpeningCustodyPaid,
  'settlement_received': kReceivedInSettlement,
  'settlement_paid': kPaidInSettlement,
  'adjustment': kCorrection,
};

const kBucketAr = <String, String>{
  'order_money': kFoodCashBox,
  'sahaba_fee': kSahabaFeesBox,
  'courier_pay': kNavCourierPay,
};

/// الرصيد الصافي بجملة مفهومة: موجب = معاه فلوس لسحابة، سالب = سحابة مدينة له.
String netLabel(dynamic net) {
  final n = numOf(net);
  if (n == 0) return kSettled;
  return n > 0 ? 'معاه لسحابة ${money(n)}' : 'سحابة مدينة له ${money(-n)}';
}

Color netColor(dynamic net) {
  final n = numOf(net);
  if (n == 0) return kInkMuted;
  return n > 0 ? kAmberInk : kSuccessText;
}

/// مدة صلاحية آخر موقع للتوزيع الأوتوماتيك.
///
/// نفس شرط `private.courier_dispatch` فى السيرفر: last_location_at > now() - 10 minutes.
/// لو الشرط اتغيّر هناك، الرقم ده يتغيّر معاه — عشان اللوحة ماتقولش «متاح» لمندوب
/// التوزيع شايفه غير مؤهل.
const kDispatchLocationMaxAge = Duration(minutes: 10);

/// آخر موقع قديم لدرجة إن التوزيع مش هيشوف المندوب. مفيش موقع خالص = قديم.
bool isLocationStale(dynamic lastLocationAt, {DateTime? now}) {
  final at = DateTime.tryParse('${lastLocationAt ?? ''}');
  if (at == null) return true;
  return (now ?? DateTime.now()).difference(at) > kDispatchLocationMaxAge;
}

/// المندوب فى اللوحة «متاح» أو «مش متاح»، بس التوزيع بيحتاج كمان موقع حديث.
/// الدالة دى بتقول هل التوزيع هيشوفه دلوقتى فعلًا.
bool isDispatchable(Map<String, dynamic> k, {DateTime? now}) =>
    k['is_active'] != false &&
    k['is_available'] == true &&
    !isLocationStale(k['last_location_at'], now: now);

/// عمر آخر موقع بكلام مفهوم (دلوقتي / قبل ٥ دقيقة / قبل ٣ ساعة / قبل يوم).
String ageLabel(Duration d) {
  if (d.inMinutes < 1) return 'دلوقتي';
  if (d.inMinutes < 60) return 'قبل ${d.inMinutes} دقيقة';
  if (d.inHours < 24) return 'قبل ${d.inHours} ساعة';
  return 'قبل ${d.inDays} يوم';
}

/// ٣ صناديق جنب بعض (فلوس الأكل / رسوم سحابة / أجر المندوب) + الصافي.
class BalanceBoxes extends StatelessWidget {
  final Map<String, dynamic> b;
  const BalanceBoxes(this.b, {super.key});

  Widget _box(String label, dynamic v, String tip) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    decoration: BoxDecoration(
      color: kFill,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
            ),
            infoTip(tip),
          ],
        ),
        Text(
          money(v),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppText.sizeMd),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _box(kFoodCashBox, b['order_money'], kCustodyIntroTip),
        _box(kSahabaFeesBox, b['sahaba_fee'], kDeliveryServiceCollectedTip),
        _box(kNavCourierPay, b['courier_pay'], kSahabaOwesTip),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: netColor(b['net']).withValues(alpha: .12),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Text(
            netLabel(b['net']),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: netColor(b['net']),
            ),
          ),
        ),
      ],
    );
  }
}

/// سبب إن مفيش مندوب للطلب (صف 8118): الحقل `no_courier_reason` في صف الطلب.
/// الأكواد من عقد الـAPI؛ أي كود مش هنا بيتجاهل (الشاشة متكسرش).
const courierNoReasonAr = <String, String>{
  'stale_location': 'موقع العميل قديم — محتاج تحديث قبل الإسناد',
  'out_of_range': 'عنوان العميل بره نطاق التوصيل',
  'low_accuracy': 'دقة موقع العميل ضعيفة',
  'courier_debt': 'فيه مناديب عليهم مديونية — موقوفين مؤقتًا',
  'no_online_couriers': 'مفيش مندوب أونلاين دلوقتي',
  'delivery_by_not_sahaba': 'المتجر بيوصّل بنفسه — مفيش مندوب سحابة',
  'not_eligible': 'مفيش مندوب مطابق لشروط الطلب',
};

// ===== مستندات المندوب (اختيارية) — 2026-12-10 =====
// نفس أسماء السيرفر: courier_documents.doc_type و couriers.vehicle_type.
const kDocNationalId = 'national_id';
const kDocDrivingLicense = 'driving_license';
const kDocVehicleLicense = 'vehicle_license';

/// الأنواع الثلاثة بالترتيب اللى بتتعرض بيه.
const kCourierDocTypes = <String>[
  kDocNationalId,
  kDocDrivingLicense,
  kDocVehicleLicense,
];

const kVehicleTypes = <String>[
  'motorcycle',
  'car',
  'bicycle',
  'tricycle',
  'other',
];

/// عدد الأيام اللى قبل الانتهاء يبدأ عندها التنبيه.
const kDocWarnDays = 14;

/// حالة المستند من تاريخ انتهائه.
enum DocStatus { valid, expiring, expired }

String docTypeLabel(String type) => switch (type) {
  kDocNationalId => kDocNationalIdLabel,
  kDocDrivingLicense => kDocDrivingLicenseLabel,
  kDocVehicleLicense => kDocVehicleLicenseLabel,
  _ => type,
};

String vehicleTypeLabel(Object? v) {
  final s = '${v ?? ''}';
  return switch (s) {
    'motorcycle' => kVehicleMotorcycle,
    'car' => kVehicleCar,
    'bicycle' => kVehicleBicycle,
    'tricycle' => kVehicleTricycle,
    'other' => kVehicleOther,
    _ => kVehicleNone,
  };
}

String docStatusLabel(DocStatus s) => switch (s) {
  DocStatus.valid => kDocStatusValid,
  DocStatus.expiring => kDocStatusExpiring,
  DocStatus.expired => kDocStatusExpired,
};

Color docStatusColor(DocStatus s) => switch (s) {
  DocStatus.valid => kSuccess,
  DocStatus.expiring => kWarn,
  DocStatus.expired => kDanger,
};

/// يوم من غير وقت (UTC) — عشان فرق الأيام ما يتأثرش بالتوقيت الصيفى.
DateTime? _day(Object? raw) {
  final t = '${raw ?? ''}'.trim();
  if (t.isEmpty) return null;
  final d = DateTime.tryParse(t);
  if (d == null) return null;
  return DateTime.utc(d.year, d.month, d.day);
}

/// حالة المستند: null = مفيش تاريخ انتهاء مسجل (مش منتهي ولا ساري).
DocStatus? docStatus(Object? expiresOn, {DateTime? today}) {
  final exp = _day(expiresOn);
  if (exp == null) return null;
  final now = today ?? DateTime.now();
  final t = DateTime.utc(now.year, now.month, now.day);
  final days = exp.difference(t).inDays;
  if (days < 0) return DocStatus.expired;
  if (days <= kDocWarnDays) return DocStatus.expiring;
  return DocStatus.valid;
}

/// أسوأ حالة في مستندات مندوب — null = مفيش مستندات مسجلة خالص.
DocStatus? worstDocStatus(List docs, {DateTime? today}) {
  DocStatus? worst;
  for (final d in docs) {
    final st = docStatus((d as Map)['expires_on'], today: today);
    if (st == null) continue;
    if (worst == null || st.index > worst.index) worst = st;
  }
  return worst;
}

/// المستندات اللي محتاجة متابعة (منتهية أو قرب تنتهي) — للتنبيه فوق الشاشة.
List<Map<String, dynamic>> docsNeedingAttention(
  List docs, {
  DateTime? today,
}) => docs
    .cast<Map<String, dynamic>>()
    .where((d) {
      final st = docStatus(d['expires_on'], today: today);
      return st == DocStatus.expired || st == DocStatus.expiring;
    })
    .toList();

/// شريحة حالة المستندات على كارت المندوب: null = مفيش مستندات (مش بنزحم الكارت).
DocStatus? courierDocsStatus(Map<String, dynamic> k, {DateTime? today}) =>
    worstDocStatus((k['documents'] as List?) ?? const [], today: today);
