import '../../../core/constants/app_strings.dart';
import '../../../core/utils/format.dart';

/// نصوص الإعلانات المشتركة بين شاشات الأدمن — مكان واحد عشان الشكل يفضل
/// واحد في بطاقة المتجر وفي شاشة التصنيفات، وتقدر تتراجع في صورة واحدة.

/// سطر حالة الإعلانات في بطاقة المتجر: مفتاح التاجر + حالة الحملة، سطر واحد.
/// سطر الإعلانات بقى عن حالة الحملة بس: المفتاح القديم `ads_enabled` مش
/// بيفلتر العرض بعد migration 105، فذكره كان بيضلّل (بيقول «مغلق» والحملة شغالة).
String adsStateLine({required String campaignText}) => campaignText;

/// وصف الحملة النشطة. `null` = لسه بنجيب، `failed` = الطلب فشل.
String adsCampaignText({
  List<Map<String, dynamic>>? campaigns,
  bool failed = false,
}) {
  if (failed) return kAdsCampaignUnknown;
  if (campaigns == null) return kAdsCampaignChecking;
  // الشغالة الأول. لو مفيش، بنقول إن فيه حملة موقوفة بدل «مفيش حملة» — الحملة
  // الموقوفة ليها فلوس وأيام متبقية، والسطر «مفيش حملة» كان بيوهم إن مفيش حاجة.
  final active = campaigns.where((c) => c['status'] == 'active').toList();
  final paused = campaigns.where((c) => c['status'] == 'paused').toList();
  final c = active.isNotEmpty ? active.first : (paused.isNotEmpty ? paused.first : null);
  if (c == null) return kAdsNoActiveCampaign;
  final title = active.isNotEmpty ? kAdsActiveCampaign : kAdsPausedCampaign;
  return '$title (${money(c['total_amount'])}، '
      '${c['days_used'] ?? 0}/${c['days_purchased'] ?? 0})';
}

/// سعر اليوم الخاص بتصنيف — بيتعرض بس لما يكون فيه سعر خاص.
String categoryAdsPriceLine(num price) => '$kCategoryAdsPrice: ${money(price)}';

/// سعر حملة «كل التصنيفات» من إعدادات المنصة.
String allCategoriesAdsPriceLine(num price) =>
    '$kAllCategoriesAdsPrice: ${money(price)}/$kAdsRequestDays';
