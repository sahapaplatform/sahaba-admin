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
      backgroundColor: Colors.white,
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
              title: Text(label, style: const TextStyle(fontSize: 14.5)),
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
              builder: (ctx) => AlertDialog(
                title: const Text(kAdPriceCustom),
                content: TextField(
                  controller: ctl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: kDailyPriceLabel,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(kAuditActionCancel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, ctl.text.trim()),
                    child: const Text(kSave),
                  ),
                ],
              ),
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
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: kFillSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBorderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                ...kids,
              ],
            ),
          );
          Widget row2(Widget a, Widget? b) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(child: a),
                const SizedBox(width: 10),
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
          final MaterialColor statusColor = archived || r['is_active'] != true
              ? Colors.red
              : r['is_published'] != true
              ? Colors.orange
              : r['is_accepting_orders'] != true
              ? Colors.amber
              : Colors.green;
          final place = d.place(r);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _pill(statusText, statusColor),
                  ],
                ),
                if (!archived && d.warnings(r).isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kAmberSoft,
                      border: Border.all(color: kAmber),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _warnChips(d, r),
                        const SizedBox(height: 8),
                        Text(
                          [
                            if (r['lat'] == null || r['lng'] == null)
                              kStoreNoPinTip,
                            if ((d.itemCount[r['id']] ?? 0) == 0)
                              kNoItemsSuffix,
                          ].join(' '),
                          style: const TextStyle(
                            fontSize: 13,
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
                  sw(kAdsEnabled, 'ads_enabled'),
                ]),
                card(kNavGroupOps, [
                  _info(
                    Icons.workspace_premium_outlined,
                    s == null
                        ? kOverviewNoSubscription
                        : '${s['plan_name_snapshot']}  •  ${expired ? kEnded : kEnds} ${dOnly(s['ends_at'])}',
                    color: expired ? Colors.red.shade800 : null,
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
                        ? Colors.green.shade800
                        : Colors.red.shade800,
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
                          color: Colors.orange.shade800,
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
                        : 'سعر التوصيل حسب محافظة المتجر: ${money(r['delivery_fee_resolved'])}',
                    color:
                        (r['delivery_fee_resolved'] == null ||
                            r['gov_unresolved'] == true)
                        ? Colors.red.shade800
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
                          color: Colors.orange.shade800,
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
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      kPaymentMethodsTip,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                const Text(
                  kActions,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 10),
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
                      color: Colors.red.shade700,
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
