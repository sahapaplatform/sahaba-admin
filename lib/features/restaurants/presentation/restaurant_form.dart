import 'package:latlong2/latlong.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../../core/widgets/map_pin_picker.dart';
import '../domain/restaurants_data.dart';
import '../state/restaurant_form_cubit.dart';

part 'restaurant_form_section.dart';
part 'restaurant_form_ui.dart';
part 'restaurant_form_logic.dart';
part 'restaurant_form_delivery.dart';

/// فورم المتجر: بيوفّر RestaurantFormCubit وبعده الويدجت بترسم الحالة بس.
class RestaurantForm extends StatelessWidget {
  final Map<String, dynamic>? r;
  final RestaurantsData d;
  const RestaurantForm(this.r, this.d, {super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => RestaurantFormCubit(r)..loadTaxonomy(r),
        child: _FormBody(r: r, d: d),
      );
}

class _FormBody extends StatefulWidget {
  final Map<String, dynamic>? r;
  final RestaurantsData d;
  const _FormBody({required this.r, required this.d});

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  late final _name = TextEditingController(text: widget.r?['name'] as String? ?? '');
  late final _phone = TextEditingController(text: widget.r?['phone'] as String? ?? '');
  late final _addr = TextEditingController(text: widget.r?['address'] as String? ?? '');
  late final _logo = TextEditingController(text: widget.r?['logo_url'] as String? ?? '');
  late final _cover = TextEditingController(text: widget.r?['cover_url'] as String? ?? '');
  late final _branch = TextEditingController(text: widget.r?['branch_name'] as String? ?? '');
  late final _dtMin = TextEditingController(text: '${widget.r?['delivery_time_min'] ?? ''}');
  late final _dtMax = TextEditingController(text: '${widget.r?['delivery_time_max'] ?? ''}');
  late final _minOrder = TextEditingController(text: '${widget.r?['min_order'] ?? ''}');
  late final _gwFeePct = TextEditingController(text: '${widget.r?['gateway_fee_pct'] ?? ''}'.replaceAll(RegExp(r'\.0+$'), ''));
  late final _gwFeeFixed = TextEditingController(text: '${widget.r?['gateway_fee_fixed'] ?? ''}'.replaceAll(RegExp(r'\.0+$'), ''));
  late final _taxPct = TextEditingController(text: '${widget.r?['tax_pct'] ?? ''}'.replaceAll(RegExp(r'\.0+$'), ''));
  late final _feeBase = TextEditingController(text: '${widget.r?['delivery_base_fee'] ?? '10'}'.replaceAll(RegExp(r'\.0+$'), ''));
  late final _feePerKm = TextEditingController(text: '${widget.r?['delivery_per_km'] ?? '0'}'.replaceAll(RegExp(r'\.0+$'), ''));
  late final _maxKm = TextEditingController(text: '${widget.r?['delivery_max_km'] ?? '10'}'.replaceAll(RegExp(r'\.0+$'), ''));
  final _mapLink = TextEditingController();
  final _mapKey = GlobalKey<MapPinPickerState>();
  late final _gov = TextEditingController(text: widget.d.placeText(widget.r, 'governorate'));
  late final _area = TextEditingController(text: widget.d.placeText(widget.r, 'area'));
  late final _bAr = TextEditingController(text: widget.r?['badge_text_ar'] as String? ?? '');
  late final _bEn = TextEditingController(text: widget.r?['badge_text_en'] as String? ?? '');
  // color is kept as #RRGGBB here; the opacity slider (0-100) is merged into #RRGGBBAA on save
  late final _bColor = TextEditingController(text: BadgeStyleControls.baseHex(widget.r?['badge_color'] as String?));
  late final _bFg = TextEditingController(text: widget.r?['badge_text_color'] as String? ?? '');
  // the branch chip on the home card / restaurant page: custom text + style, all optional
  late final _chipAr = TextEditingController(text: widget.r?['branch_chip_text_ar'] as String? ?? '');
  late final _chipEn = TextEditingController(text: widget.r?['branch_chip_text_en'] as String? ?? '');
  late final _chipColor = TextEditingController(text: widget.r?['branch_chip_text_color'] as String? ?? '');
  late final _chipBg = TextEditingController(text: BadgeStyleControls.baseHex(widget.r?['branch_chip_bg_color'] as String?));
  final _logoPend = PendingImage();
  final _coverPend = PendingImage();

  /// أخطاء الحقول من آخر محاولة حفظ: مفتاح الحقل ← الرسالة (الشاشة بتعلّم الحقل نفسه).
  final Map<String, String> _fieldErrors = {};
  final _gName = GlobalKey();
  final _gGov = GlobalKey();
  final _gType = GlobalKey();

  GlobalKey? _keyOf(String f) => switch (f) {
        'name' => _gName,
        'gov' => _gGov,
        'storeType' => _gType,
        _ => null,
      };

  void _clearField(String f) {
    if (_fieldErrors.remove(f) != null) _bump();
  }

  /// بديل setState القديم: أي تغيير فى نص كونترولر بيزوّد الرقم فيعيد الرسم.
  final _tick = ValueNotifier<int>(0);

  void _bump() => _tick.value++;

  @override
  void dispose() {
    _tick.dispose();
    for (final c in [
      _name, _phone, _addr, _logo, _cover, _branch, _dtMin, _dtMax, _minOrder,
      _gwFeePct, _gwFeeFixed, _taxPct, _feeBase, _feePerKm, _maxKm, _mapLink,
      _gov, _area, _bAr, _bEn, _bColor, _bFg, _chipAr, _chipEn, _chipColor, _chipBg,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  RestaurantFormDraft _draft() => RestaurantFormDraft(
        name: _name.text,
        phone: _phone.text,
        address: _addr.text,
        logoUrl: _logo.text,
        coverUrl: _cover.text,
        branch: _branch.text,
        gov: _gov.text,
        area: _area.text,
        dtMin: _dtMin.text,
        dtMax: _dtMax.text,
        minOrder: _minOrder.text,
        gwFeePct: _gwFeePct.text,
        gwFeeFixed: _gwFeeFixed.text,
        taxPct: _taxPct.text,
        feeBase: _feeBase.text,
        feePerKm: _feePerKm.text,
        maxKm: _maxKm.text,
        badgeAr: _bAr.text,
        badgeEn: _bEn.text,
        badgeColor: _bColor.text,
        badgeFg: _bFg.text,
        chipAr: _chipAr.text,
        chipEn: _chipEn.text,
        chipColor: _chipColor.text,
        chipBg: _chipBg.text,
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: _tick,
        builder: (context, _, _) => BlocBuilder<RestaurantFormCubit, RestaurantFormState>(
          builder: (context, s) => _dialog(context, s),
        ),
      );

  Widget _dialog(BuildContext context, RestaurantFormState s) {
    final c = context.read<RestaurantFormCubit>();
    final isNew = widget.r == null;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xl),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.sm, AppSpacing.md),
            child: Row(children: [
              Expanded(
                  child: Text(isNew ? kStoreNew : kStoreEdit,
                      style: const TextStyle(fontSize: AppText.size2xl, fontWeight: FontWeight.w800))),
              IconButton(
                  onPressed: s.busy ? null : () => Navigator.pop(context, false),
                  icon: const Icon(Icons.close),
                  tooltip: kClose),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xs, AppSpacing.xl, AppSpacing.md),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(kRequiredFieldsTip,
                  style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Section(kBasicsSection, Icons.storefront_outlined, [
                  _f(kStoreNameLabel, _name, kStoreNameTip,
                      key: _gName, error: _fieldErrors['name'], onChanged: (_) => _clearField('name')),
                  _f(kBranch, _branch, kStoreBranchTip, hint: kExampleBranch, maxLength: 60),
                  _f(kPhone, _phone, kStorePhoneTip, ltr: true, kb: TextInputType.phone),
                ], step: 1, hint: kStoreBasicsTip, open: s.isOpen(kBasicsSection), onToggle: () => c.toggleSection(kBasicsSection)),
                _deliverySection(s),
                _Section(kTaxonomySection, Icons.category_outlined, [
                  DropdownButtonFormField<String>(
                    initialValue: s.types.any((t) => '${t['id']}' == s.storeTypeId) ? s.storeTypeId : null,
                    key: _gType,
                    decoration: InputDecoration(
                        labelText: kStoreTypeLabel, errorText: _fieldErrors['storeType']),
                    items: [
                      for (final t in s.types)
                        DropdownMenuItem(
                            value: '${t['id']}',
                            child: Text('${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : kClosedSuffix}')),
                    ],
                    onChanged: s.busy ? null : (v) => c.setStoreType(v),
                  ),
                  _h(kStoreTypeTip),
                  const SizedBox(height: AppSpacing.md),
                  _sub(kCategories),
                  if (s.cats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(kStoreNoSubCategories, style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
                    )
                  else if (s.visCats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(kNoSubCategoriesForType, style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final cat in s.visCats)
                            FilterChip(
                              selected: s.catSel.contains('${cat['id']}'),
                              onSelected: s.busy ? null : (v) => c.setCategory('${cat['id']}', v),
                              label: Text('${cat['name_ar'] ?? cat['name_en'] ?? cat['label']}'),
                            ),
                        ],
                      ),
                    ),
                ], step: 3, hint: kStoreCategoriesTip, open: s.isOpen(kTaxonomySection, collapsed: !isNew), onToggle: () => c.toggleSection(kTaxonomySection, collapsed: !isNew)),
                _Section(kStoreLocation, Icons.place_outlined, [
                  _f(kGovernorateLabel, _gov, kGovernorateWriteTip,
                      hint: kExampleAlexandria, maxLength: 80,
                      key: _gGov, error: _fieldErrors['gov'], onChanged: (_) => _clearField('gov')),
                  _f(kArea, _area, kStoreAreaTip, hint: kExampleSmouha, maxLength: 80),
                  _f(kAddressDetails, _addr, kStoreAddressTip),
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text(kStoreAddressNote,
                        style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kAmberInk, fontWeight: FontWeight.w600)),
                  ),
                ], step: 4, hint: kStoreAddressLabel, open: s.isOpen(kStoreLocation, collapsed: !isNew), onToggle: () => c.toggleSection(kStoreLocation, collapsed: !isNew)),
                _Section(kImages, Icons.image_outlined, [
                  _label(kLogoLabel, kLogoImageTip),
                  ImageField(controller: _logo, restaurantId: widget.r?['id'] as String?, kind: 'logo', pending: _logoPend, label: kLogo),
                  const SizedBox(height: AppSpacing.lg),
                  _label(kCoverImage, kCoverImageTip),
                  ImageField(controller: _cover, restaurantId: widget.r?['id'] as String?, kind: 'cover', pending: _coverPend, label: kCover),
                  const SizedBox(height: AppSpacing.md),
                ], step: 5, hint: kStoreImagesTip, open: s.isOpen(kImages, collapsed: !isNew), onToggle: () => c.toggleSection(kImages, collapsed: !isNew)),
                _Section(kOnStoreCard, Icons.local_offer_outlined, [
                  _sub(kBadge),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(kBadgeEnable, style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text(kBadgeOffTip),
                    value: s.badgeOn,
                    onChanged: (v) => c.setBadgeOn(v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(kShowPlanBadge, style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text(kPlanBadgeTip),
                    value: s.showPlanBadge,
                    onChanged: (v) => c.setShowPlanBadge(v),
                  ),
                  _dt(kPlanBadgeStart, s.planStart, kPlanBadgeStartsTip, c.setPlanStart),
                  _dt(kPlanBadgeEnd, s.planEnd, kPlanBadgeEndsTip, c.setPlanEnd),
                  const SizedBox(height: AppSpacing.sm),
                  _badgePreview(s),
                  _dt(kBadgeStart, s.badgeStart, kBadgeStartsTip, c.setBadgeStart),
                  _dt(kBadgeEnd, s.badgeEnd, kBadgeEndsTip, c.setBadgeEnd),
                  _f(kBadgeTextAr, _bAr, kBadgeTextTip, maxLength: 20, onChanged: (_) => _bump(), hint: kNew),
                  _f('Badge text (English)', _bEn, kBadgeTextEnTip, maxLength: 20, ltr: true),
                  BadgeStyleControls(
                    bgColor: _bColor,
                    bgOpacity: s.badgeOpacity,
                    onBgOpacity: c.setBadgeOpacity,
                    textColor: _bFg,
                    fontWeight: s.badgeWeight,
                    onFontWeight: c.setBadgeWeight,
                    defaultBgHex: defaultBadgeHex,
                    defaultFgHex: _badgeAutoFg(s),
                    previewText: _bAr.text.trim().isEmpty ? kNew : _bAr.text.trim(),
                    bgPresets: const ['#E4570F', '#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#212121'],
                    onChanged: _bump,
                  ),
                  const Divider(height: 28),
                  _sub(kAd),
                  // الوصف كان جوه الـSwitchListTile فبيطوّل صف الإعلان لـ٣ سطور
                  // (١٠٨px مقابل ٦٤px لصف الشارة). بقى سطر فوق الصف زي باقي الأقسام،
                  // والصف نفسه بقى زي صف الشارة بالحرف: title + value + onChanged.
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(kAdsEnabledSwitchTip,
                        style: const TextStyle(
                            fontSize: AppText.sizeXs, height: 1.5, color: kInkMuted, fontWeight: FontWeight.w600)),
                  ),
                  // مؤقت: بيقول لنا الضغطة وصلت للصف ولا لأ. بيتشال بعد ما نتأكد.
                  Listener(
                    onPointerDown: (e) => debugPrint('DIAG ads row pointerDown ${e.localPosition}'),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(kAdsEnabledSwitch, style: TextStyle(fontWeight: FontWeight.w700)),
                      value: s.adsEnabled,
                      onChanged: (v) => c.setAdsEnabled(v),
                    ),
                  ),
                  BadgeStyleControls(
                    textAr: _chipAr,
                    textArLabel: kAdTextAr,
                    textArHelp: kBadgeFreeTextTip,
                    textArHint: kExamplePro,
                    textEn: _chipEn,
                    textEnLabel: 'Ad text (English)',
                    textEnHelp: kAdTextEnTip,
                    previewText: _chipAr.text.trim(),
                    bgColor: _chipBg,
                    bgOpacity: s.chipOpacity,
                    onBgOpacity: c.setChipOpacity,
                    textColor: _chipColor,
                    fontWeight: s.chipWeight,
                    onFontWeight: c.setChipWeight,
                    defaultBgHex: defaultChipBgHex,
                    defaultFgHex: defaultChipFgHex,
                    onChanged: _bump,
                  ),
                  _dt(kAdStart, s.chipStart, kAdStartsTip, c.setChipStart),
                  _dt(kAdEnd, s.chipEnd, kAdEndsTip, c.setChipEnd),
                ], step: 6, hint: kBadgeAndAdTip, // قسم ٦ بيتفتح تلقائيًا لما مفتاح الإعلانات يبقى مقفول، عشان المفتاح
                // مايفضلش مستخبي جوه قسم مقفول.
                open: s.isOpen(kOnStoreCard, collapsed: !isNew), onToggle: () => c.toggleSection(kOnStoreCard, collapsed: !isNew)),
              ]),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
            child: Row(children: [
              Expanded(
                  child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: s.busy ? null : _save,
                      child: Text(s.busy ? kSavingNow : kSave))),
              const SizedBox(width: AppSpacing.md),
              TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
                  onPressed: s.busy ? null : () => Navigator.pop(context, false),
                  child: const Text(kAuditActionCancel)),
            ]),
          ),
        ]),
      ),
    );
  }
}
