part of 'restaurants_page.dart';

extension on _RestaurantsPageState {
  Widget _card(
    RestaurantsData d,
    Map<String, dynamic> r,
    Map<String, dynamic>? s,
    bool expired,
    String statusText,
    Color statusColor,
  ) {
    final custOpen = r['customer_open'] == true;
    final typeName = d.typeNameOf(r);
    final place = d.place(r);
    final subText = s == null
        ? kOverviewNoSubscription
        : '${s['plan_name_snapshot']}  •  ${expired ? kEnded : kEnds} ${dOnly(s['ends_at'])}';
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: InkWell(
        onTap: () => _details(d, r),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${storeNo(r)}  ${r['name']}'.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppText.sizeXl,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _pill(statusText, statusColor),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(Icons.chevron_left, color: kInkMuted),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              // سطر واحد مجمع: التصنيف الرئيسي + تنبيه لو ناقص + المكان. التليفون والتصنيفات
              // الفرعية اتشالوا من الكارت (موجودين في صفحة التفاصيل) عشان القايمة تبقى خفيفة.
              _info(
                Icons.category_outlined,
                [
                  if (typeName != null) typeName else kNoStoreType,
                  if (d.catsOf(r).isEmpty) kNoCategory,
                  if (place.isNotEmpty) place,
                ].join('  •  '),
                color: (typeName == null || d.catsOf(r).isEmpty)
                    ? kAmberInk
                    : null,
              ),
              _info(
                Icons.workspace_premium_outlined,
                subText,
                color: expired ? kDangerDeep : null,
              ),
              if (r['is_partner'] == true || r['delivery_by'] == 'sahaba')
                _info(
                  Icons.handshake_outlined,
                  r['is_partner'] == true
                      ? kPartnerDeliveryLabel
                      : kDeliveryBySahaba,
                  color: kBrand,
                ),
              if (r['archived_at'] == null) _warnChips(d, r),
              if (!custOpen && r['archived_at'] == null)
                _info(
                  Icons.visibility_off_outlined,
                  kClosedForCustomer,
                  color: kDangerDeep,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _warnChips(RestaurantsData d, Map<String, dynamic> r) {
    final w = d.warnings(r);
    if (w.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final t in w)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: kAmberSoft,
                border: Border.all(color: kAmber),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: kAmberInk,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    t,
                    style: const TextStyle(
                      fontSize: AppText.sizeXs,
                      fontWeight: FontWeight.w700,
                      color: kAmberDeep,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _pill(String t, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
    decoration: BoxDecoration(
      color: c.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(
      t,
      style: TextStyle(
        color: Color.alphaBlend(kInk.withValues(alpha: 0.25), c),
        fontWeight: FontWeight.w700,
        fontSize: AppText.sizeXs,
        height: 1.4,
      ),
    ),
  );

  Widget _info(IconData i, String t, {bool ltr = false, Color? color}) =>
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Row(
          children: [
            Icon(i, size: 16, color: color ?? kInkMuted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                t,
                textDirection: ltr ? TextDirection.ltr : null,
                textAlign: ltr ? TextAlign.right : null,
                style: TextStyle(
                  fontSize: AppText.sizeSm,
                  height: 1.5,
                  color: color ?? kInk,
                ),
              ),
            ),
          ],
        ),
      );
}
