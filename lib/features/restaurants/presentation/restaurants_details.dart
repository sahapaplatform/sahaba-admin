part of 'restaurants_page.dart';

extension on _RestaurantsPageState {
  Future<void> _details(RestaurantsData d, Map<String, dynamic> r0) async {
    final r = Map<String, dynamic>.from(r0);
    final s = d.subOf(r['id'] as String);
    final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
    final expired = end == null || end.isBefore(DateTime.now());
    final archived = r['archived_at'] != null;
    // actions that open another dialog close the sheet first
    void then(VoidCallback f) {
      Navigator.of(context).pop();
      f();
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhite,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sc) => StatefulBuilder(
        builder: (sc, setS) {
          Widget sw(String label, String field, {bool dflt = false}) {
            final v = dflt ? r[field] != false : r[field] == true;
            return SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(label, style: const TextStyle(fontSize: AppText.sizeMd)),
              value: v,
              onChanged: (nv) async {
                try {
                  await Api.i.update('restaurants', r['id'] as String, {
                    field: nv,
                  });
                  setS(() => r[field] = nv);
                  _load();
                } catch (e) {
                  if (mounted) toast(context, errText(e), error: true);
                }
              },
            );
          }

          // سعر الإعلان الخاص بالمتجر: فاضى = يرجع لسعر المنصة (ads.daily_price)
          Future<void> adPrice() async {
            final ctl = TextEditingController(
              text: r['ads_daily_price'] == null
                  ? ''
                  : '${numOf(r['ads_daily_price'])}',
            );
            final v = await showDialog<String>(
              context: context,
              builder: (ctx) => FormDialog(
title: kAdPriceCustom,
cancelLabel: kAuditActionCancel,
onCancel: () => Navigator.pop(ctx),
confirmLabel: kSave,
onConfirm: () => Navigator.pop(ctx, ctl.text.trim()),
child: TextField(
                  controller: ctl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: kDailyPriceLabel,
                  ),
                )),
            );
            if (v == null) return;
            try {
              final n = v.isEmpty ? null : num.parse(v);
              await Api.i.update('restaurants', r['id'] as String, {
                'ads_daily_price': n,
              });
              setS(() => r['ads_daily_price'] = n);
              _load();
            } catch (e) {
              if (mounted) toast(context, errText(e), error: true);
            }
          }

          Widget card(String title, List<Widget> kids) => Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: AppSpacing.lg),
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
            decoration: BoxDecoration(
              color: kFillSoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: kBorderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppText.sizeLg,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...kids,
              ],
            ),
          );
          Widget row2(Widget a, Widget? b) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              children: [
                Expanded(child: a),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: b ?? const SizedBox()),
              ],
            ),
          );
          Widget btn(IconData i, String t, VoidCallback f, {Color? color}) =>
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: f,
                  style: color == null
                      ? null
                      : OutlinedButton.styleFrom(foregroundColor: color),
                  icon: Icon(i, size: 18),
                  label: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              );
          final statusText = archived
              ? kArchivedBadge
              : r['is_active'] != true
              ? kStopped
              : r['is_published'] != true
              ? kNotVisibleToCustomers
              : r['is_accepting_orders'] != true
              ? kClosedForOrders
              : kOn;
          final Color statusColor = archived || r['is_active'] != true
              ? kDanger
              : r['is_published'] != true
              ? kWarn
              : r['is_accepting_orders'] != true
              ? kAmber
              : kSuccess;
          final place = d.place(r);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xs, AppSpacing.xl, AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${r['name']}',
                        style: const TextStyle(
                          fontSize: AppText.size2xl,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _pill(statusText, statusColor),
                  ],
                ),
                if (!archived && d.warnings(r).isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: kAmberSoft,
                      border: Border.all(color: kAmber),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _warnChips(d, r),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          [
                            if (r['lat'] == null || r['lng'] == null)
                              kStoreNoPinTip,
                            if ((d.itemCount[r['id']] ?? 0) == 0)
                              kNoItemsSuffix,
                          ].join(' '),
                          style: const TextStyle(
                            fontSize: AppText.sizeSm,
                            height: 1.5,
                            color: kAmberDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                card(kStatus, [
                  sw(kOn, 'is_active'),
                  sw(kVisibleToCustomers, 'is_published'),
                  sw(kAcceptingOrders, 'is_accepting_orders'),
                  sw(kHideAccountsCard, 'accounts_card_hidden'),
                  sw(kHideSubscriptionCard, 'subscription_card_hidden'),
                  // مفتاح «الإعلانات مفعّلة» اتشال: بعد migration 105 بقى مش
                  // بيفلتر عرض الإعلان، فكان بيعرض «مغلق» وفيه حملة شغالة
                  // بتتخصم. اللي بيتحكم في العرض هو حالة الحملة (active).
                  AdsStateLine(restaurantId: '${r['id']}'),
                  // المفتاح مش بيفلتر عرض الإعلان، بس هو اللي بيسمح بإنشاء حملة
                  // جديدة — فبيتعرض سطر قراءة فقط ومعاه مكان تغييره.
                  _info(Icons.campaign_outlined,
                      '${r['ads_enabled'] == true ? kAdsKeyStateOn : kAdsKeyStateOff} — $kAdsKeyWhereToChange'),
                  _info(Icons.info_outline, kAdsEnabledNote),
                ]),
                card(kNavGroupOps, [
                  _info(
                    Icons.workspace_premium_outlined,
                    s == null
                        ? kOverviewNoSubscription
                        : '${s['plan_name_snapshot']}  •  ${expired ? kEnded : kEnds} ${dOnly(s['ends_at'])}',
                    color: expired ? kDangerDeep : null,
                  ),
                  _info(Icons.local_offer_outlined, _badgeStatus(r)),
                  if (numOf(r['min_order']) > 0)
                    _info(
                      Icons.shopping_basket_outlined,
                      'أقل طلب ${money(r['min_order'])}',
                    ),
                  _info(
                    Icons.storefront_outlined,
                    _custStatus(r),
                    color: r['customer_open'] == true
                        ? kSuccessDeep
                        : kDangerDeep,
                  ),
                ]),
                card(kStoreData, [
                  if ('${r['phone'] ?? ''}'.isNotEmpty)
                    _info(Icons.phone_outlined, '${r['phone']}', ltr: true),
                  if ('${r['branch_name'] ?? ''}'.isNotEmpty)
                    _info(Icons.account_tree_outlined, '${r['branch_name']}'),
                  if (place.isNotEmpty) _info(Icons.place_outlined, place),
                  if ('${r['address'] ?? ''}'.isNotEmpty)
                    _info(Icons.home_outlined, '${r['address']}'),
                ]),
                card(kLocationAndDelivery, [
                  r['lat'] == null || r['lng'] == null
                      ? _info(
                          Icons.location_off_outlined,
                          kNoMapPinHidden,
                          color: kAmberInk,
                        )
                      : _info(
                          Icons.place_outlined,
                          '${r['lat']}, ${r['lng']}',
                          ltr: true,
                        ),
                  _info(
                    Icons.delivery_dining_outlined,
                    (r['delivery_fee_resolved'] == null ||
                            r['gov_unresolved'] == true)
                        ? kDeliveryPriceGovernorateMissing
                        : 'سعر التوصيل حسب محافظة المتجر: '
                              '${money(r['delivery_fee_resolved'])}'
                              '${_perKmSuffix(r)}',
                    color:
                        (r['delivery_fee_resolved'] == null ||
                            r['gov_unresolved'] == true)
                        ? kDangerDeep
                        : null,
                  ),
                  _info(
                    Icons.handshake_outlined,
                    r['is_partner'] == true
                        ? kPartnerStoreTip
                        : r['delivery_by'] == 'sahaba'
                        ? kDeliveryBySahabaTip
                        : kDeliveryByStore,
                    color:
                        r['is_partner'] == true || r['delivery_by'] == 'sahaba'
                        ? kBrand
                        : null,
                  ),
                  _info(
                    Icons.social_distance_outlined,
                    'أقصى مسافة توصيل: ${r['delivery_max_km'] ?? '-'} كم',
                  ),
                ]),
                card(kTaxonomySection, [
                  _info(
                    Icons.category_outlined,
                    'التصنيف الرئيسي: ${d.typeNameOf(r) ?? kNotSet}',
                  ),
                  d.catsOf(r).isEmpty
                      ? _info(
                          Icons.fastfood_outlined,
                          kNoCategoryPick,
                          color: kAmberInk,
                        )
                      : _info(
                          Icons.fastfood_outlined,
                          'التصنيفات: ${d.catsOf(r).join(kCommaSeparator)}',
                        ),
                ]),
                card(kPaymentMethods, [
                  sw(kPayCashOnDelivery, 'accepts_cash', dflt: true),
                  sw(kPayCard, 'accepts_card', dflt: true),
                  sw(kPayWallet, 'accepts_wallet', dflt: true),
                  const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      kPaymentMethodsTip,
                      style: TextStyle(
                        fontSize: AppText.sizeXs,
                        height: 1.5,
                        color: kInkSoft,
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: AppSpacing.xl),
                const Text(
                  kActions,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: AppText.sizeLg),
                ),
                const SizedBox(height: AppSpacing.md),
                row2(
                  btn(Icons.edit, kEdit, () => then(() => _edit(r))),
                  btn(
                    Icons.schedule,
                    kWorkingHours,
                    () => then(() => _hours(r)),
                  ),
                ),
                row2(
                  btn(
                    Icons.workspace_premium,
                    kSubscription,
                    () => then(() => _sub(d, r)),
                  ),
                  btn(Icons.campaign_outlined, kAdPriceCustom, () => adPrice()),
                ),
                StoreCodesActions(
                  onMerchantCode: () => then(() => _rotateMerchant(r)),
                  onReceptionCode: () => then(() => _rotateReception(r)),
                ),
                // المتجر اللي ناقصه كود: زرار واحد بيطلع الكودين مع بعض (صف 819b).
                if (storeNeedsCodes(r)) ...[
                  const SizedBox(height: AppSpacing.sm),
                  btn(Icons.key_outlined, kIssueCodes, () => then(() => _issueCodes(r))),
                ],
                row2(
                  btn(
                    Icons.link,
                    kCopyStoreLink,
                    () => copyText(
                      context,
                      'https://sahabah.vercel.app/${r['slug']}',
                    ),
                  ),
                  archived
                      ? btn(
                          Icons.restore,
                          kRestore,
                          () => then(() => _restore(r)),
                        )
                      : null,
                ),
                if (!archived) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                  row2(
                    btn(
                      Icons.archive_outlined,
                      kArchive,
                      () => then(() => _archive(r)),
                    ),
                    btn(
                      Icons.delete_outline,
                      kDeletePermanently,
                      () => then(() => _hardDelete(r)),
                      color: kDanger,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _badgeStatus(Map<String, dynamic> r) {
    if (r['badge_enabled'] != true) return kBadgeStoppedShort;
    final s = DateTime.tryParse('${r['badge_starts_at'] ?? ''}')?.toLocal();
    final e = DateTime.tryParse('${r['badge_ends_at'] ?? ''}')?.toLocal();
    String f(DateTime t) =>
        '${t.year}/${t.month.toString().padLeft(2, '0')}/${t.day.toString().padLeft(2, '0')} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    if (s != null && s.isAfter(now)) return 'الشارة: هتبدأ ${f(s)}';
    if (e != null && !e.isAfter(now)) return 'الشارة: انتهت ${f(e)}';
    return e == null ? kBadgeNoEnd : 'الشارة: شغالة وتنتهي ${f(e)}';
  }

  String _custStatus(Map<String, dynamic> r) {
    if (r['customer_open'] == true) return kOpenForCustomerShort;
    const names = {
      'archived': kArchivedBadge,
      'inactive': kStopped,
      'unpublished': kNotVisible,
      'not_accepting': kNotAccepting,
      'no_subscription': kSubscriptionExpired,
      'order_cap': kMonthlyOrderCapReached,
      'outside_hours': kOutsideHours,
    };
    final rs = ((r['closed_reasons'] as List?) ?? const [])
        .map((x) => names['$x'] ?? '$x')
        .toList();
    final h = r['hours_today'];
    final hs = h != null && '$h'.isNotEmpty && rs.contains(kOutsideHours)
        ? (h == 'closed' ? kDayOffTodaySuffix : ' (النهاردة $h)')
        : '';
    return 'عند العميل: مقفول - ${rs.join(kCommaSeparator)}$hs';
  }
}


/// سطر الإعلانات في بطاقة المتجر: مفتاح التاجر + هل فيه حملة نشطة.
/// الاتنين مستقلين: `ads_pick` مش بتشترط `ads_enabled`، فالحملة النشطة بتظهر
/// للعميل ما دام المتجر مستقبل طلبات وفاتح — فالسطر بيقول الاتنين مع بعض.
/// الأرقام من `GET admin/ads/campaigns?restaurant_id=&status=active`.
class AdsStateLine extends StatefulWidget {
  final String restaurantId;

  /// حقن البيانات في التست/المعاينة. `null` = بينده الـAPI الحقيقي.
  final Future<List<Map<String, dynamic>>> Function()? loader;

  const AdsStateLine({
    super.key,
    required this.restaurantId,
    this.loader,
  });

  @override
  State<AdsStateLine> createState() => _AdsStateLineState();
}

class _AdsStateLineState extends State<AdsStateLine> {
  List<Map<String, dynamic>>? _campaigns;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final l = await (widget.loader ??
          // من غير فلتر حالة: السطر بيفرّق بين حملة شغالة وحملة موقوفة،
          // و«مفيش حملة» تبقى للناس اللي فعلاً ملهاش حملات.
          () => AdsApi.i.campaigns(restaurantId: widget.restaurantId))();
      if (mounted) setState(() => _campaigns = l);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = adsStateLine(
      campaignText: adsCampaignText(campaigns: _campaigns, failed: _failed),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.campaign_outlined, size: 18, color: kInkSoft),
          AppSpacing.hGapSm,
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: AppText.sizeSm, height: 1.5, color: kInkSoft),
            ),
          ),
        ],
      ),
    );
  }
}

/// سعر الكيلو اللي بيتحسب على العميل: من تفصيل التسعير اللي الـAPI بيرجّعه،
/// ولو مش موجود نرجع لسعر الكيلو المخزّن على المتجر. صفر = مفيش سطر زيادة.
String _perKmSuffix(Map<String, dynamic> r) {
  final p = r['delivery_pricing'];
  final perKm = p is Map
      ? numOf(p['per_km'] ?? r['delivery_per_km'])
      : numOf(r['delivery_per_km']);
  return perKm > 0 ? ' + ${money(perKm)} لكل كيلومتر' : '';
}
