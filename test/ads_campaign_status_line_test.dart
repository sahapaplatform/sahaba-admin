import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_text.dart';

/// سطر حالة الحملة في بطاقة المتجر: كان بيعرض أول حملة راجعة من السيرفر،
/// وكان بيقول «مفيش حملة» لما مفيش حملة شغالة حتى لو فيه حملة موقوفة بفلوس وأيام.
void main() {
  final active = {'status': 'active', 'total_amount': 280, 'days_used': 1, 'days_purchased': 7};
  final paused = {'status': 'paused', 'total_amount': 150, 'days_used': 1, 'days_purchased': 10};
  final rejected = {'status': 'rejected', 'total_amount': 105, 'days_used': 0, 'days_purchased': 7};

  test('لسه بنجيب / الطلب فشل', () {
    expect(adsCampaignText(campaigns: null), kAdsCampaignChecking);
    expect(adsCampaignText(campaigns: [], failed: true), kAdsCampaignUnknown);
  });

  test('حملة شغالة بتغلب الموقوفة', () {
    final t = adsCampaignText(campaigns: [paused, rejected, active]);
    expect(t, contains(kAdsActiveCampaign));
    expect(t, isNot(contains(kAdsPausedCampaign)));
  });

  test('مفيش شغالة بس فيه موقوفة: السطر بيقول موقوفة مش «مفيش حملة»', () {
    final t = adsCampaignText(campaigns: [paused, rejected]);
    expect(t, contains(kAdsPausedCampaign));
    expect(t, isNot(contains(kAdsNoActiveCampaign)));
  });

  test('مفيش أي حملة شغالة أو موقوفة: «مفيش حملة»', () {
    expect(adsCampaignText(campaigns: [rejected]), kAdsNoActiveCampaign);
    expect(adsCampaignText(campaigns: const []), kAdsNoActiveCampaign);
  });
}
