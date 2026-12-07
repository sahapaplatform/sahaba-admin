import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/map_pin_picker.dart';
import '../domain/restaurants_data.dart';

part 'restaurant_form_section.dart';
part 'restaurant_form_ui.dart';
part 'restaurant_form_logic.dart';
part 'restaurant_form_delivery.dart';

class RestaurantForm extends StatefulWidget {
  final Map<String, dynamic>? r;
  final RestaurantsData d;
  const RestaurantForm(this.r, this.d);
  @override
  State<RestaurantForm> createState() => _RestaurantFormState();
}

class _RestaurantFormState extends State<RestaurantForm> {
  late final _name = TextEditingController(
    text: widget.r?['name'] as String? ?? '',
  );
  late final _phone = TextEditingController(
    text: widget.r?['phone'] as String? ?? '',
  );
  late final _addr = TextEditingController(
    text: widget.r?['address'] as String? ?? '',
  );
  late final _logo = TextEditingController(
    text: widget.r?['logo_url'] as String? ?? '',
  );
  late final _cover = TextEditingController(
    text: widget.r?['cover_url'] as String? ?? '',
  );
  late final _branch = TextEditingController(
    text: widget.r?['branch_name'] as String? ?? '',
  );
  late final _dtMin = TextEditingController(
    text: '${widget.r?['delivery_time_min'] ?? ''}',
  );
  late final _dtMax = TextEditingController(
    text: '${widget.r?['delivery_time_max'] ?? ''}',
  );
  late final _minOrder = TextEditingController(
    text: '${widget.r?['min_order'] ?? ''}',
  );
  // موقع المتجر وسعر التوصيل (القسم في restaurant_form_delivery.dart)
  late LatLng? _pin = (widget.r?['lat'] is num && widget.r?['lng'] is num)
      ? LatLng(
          (widget.r!['lat'] as num).toDouble(),
          (widget.r!['lng'] as num).toDouble(),
        )
      : null;
  late final _gwFeePct = TextEditingController(
    text: '${widget.r?['gateway_fee_pct'] ?? ''}'.replaceAll(
      RegExp(r'\.0+\$'),
      '',
    ),
  );
  late final _gwFeeFixed = TextEditingController(
    text: '${widget.r?['gateway_fee_fixed'] ?? ''}'.replaceAll(
      RegExp(r'\.0+\$'),
      '',
    ),
  );
  late final _taxPct = TextEditingController(
    text: '${widget.r?['tax_pct'] ?? ''}'.replaceAll(RegExp(r'\.0+\$'), ''),
  );
  late final _feeBase = TextEditingController(
    text: '${widget.r?['delivery_base_fee'] ?? '10'}'.replaceAll(
      RegExp(r'\.0+$'),
      '',
    ),
  );
  late final _feePerKm = TextEditingController(
    text: '${widget.r?['delivery_per_km'] ?? '0'}'.replaceAll(
      RegExp(r'\.0+$'),
      '',
    ),
  );
  late final _maxKm = TextEditingController(
    text: '${widget.r?['delivery_max_km'] ?? '10'}'.replaceAll(
      RegExp(r'\.0+$'),
      '',
    ),
  );
  final _mapLink = TextEditingController();
  final _mapKey = GlobalKey<MapPinPickerState>();
  bool _linkBusy = false;
  late final _gov = TextEditingController(
    text: widget.d.placeText(widget.r, 'governorate'),
  );
  late final _area = TextEditingController(
    text: widget.d.placeText(widget.r, 'area'),
  );
  late final _bAr = TextEditingController(
    text: widget.r?['badge_text_ar'] as String? ?? '',
  );
  late final _bEn = TextEditingController(
    text: widget.r?['badge_text_en'] as String? ?? '',
  );
  // color is kept as #RRGGBB here; the opacity slider (0-100) is merged into #RRGGBBAA on save
  late final _bColor = TextEditingController(
    text: BadgeStyleControls.baseHex(widget.r?['badge_color'] as String?),
  );
  late double _bOpacity = BadgeStyleControls.opacityOf(
    widget.r?['badge_color'] as String?,
  );
  late final _bFg = TextEditingController(
    text: widget.r?['badge_text_color'] as String? ?? '',
  );
  late int _bWeight = (widget.r?['badge_font_weight'] as num?)?.toInt() ?? 700;
  // the branch chip on the home card / restaurant page: custom text + style, all optional
  late final _chipAr = TextEditingController(
    text: widget.r?['branch_chip_text_ar'] as String? ?? '',
  );
  late final _chipEn = TextEditingController(
    text: widget.r?['branch_chip_text_en'] as String? ?? '',
  );
  late final _chipColor = TextEditingController(
    text: widget.r?['branch_chip_text_color'] as String? ?? '',
  );
  late final _chipBg = TextEditingController(
    text: BadgeStyleControls.baseHex(
      widget.r?['branch_chip_bg_color'] as String?,
    ),
  );
  late double _chipBgOpacity = BadgeStyleControls.opacityOf(
    widget.r?['branch_chip_bg_color'] as String?,
  );
  late int _chipWeight =
      (widget.r?['branch_chip_font_weight'] as num?)?.toInt() ?? 800;
  static const _defaultChipBgHex = '#F0F1F0';
  static const _defaultChipFgHex = '#121514';
  static const _defaultBadgeHex = '#E4570F';
  // the customer picks dark/white text from the background as it looks over white; the preview matches it
  final _logoPend = PendingImage();
  final _coverPend = PendingImage();
  bool _busy = false;
  List<Map<String, dynamic>> _cats = [];
  List<Map<String, dynamic>> _types = [];
  String? _storeTypeId;
  final Set<String> _catSel = {};
  Set<String> _catOrig = {};
  DateTime? _chipStart;
  DateTime? _chipEnd;
  DateTime? _planStart;
  DateTime? _planEnd;
  late bool _bOn;
  bool _showPlan = false;
  String _deliveryBy = 'restaurant';
  bool _isPartner = false;
  bool _hideAccounts = false;
  bool _hideSubscription = false;
  DateTime? _bStart;
  DateTime? _bEnd;

  void _setState(void Function() fn) => setState(fn);

  @override
  void initState() {
    super.initState();
    final r = widget.r;
    if (r == null) {
      // same default the platform always had: "new" badge for 30 days from now
      final n = DateTime.now();
      _bOn = true;
      _bStart = DateTime(n.year, n.month, n.day, n.hour, n.minute);
      _bEnd = _bStart!.add(const Duration(days: 30));
    } else {
      _bOn = r['badge_enabled'] == true;
      _showPlan = r['show_plan_badge'] == true;
      _deliveryBy = r['delivery_by'] == 'sahaba' ? 'sahaba' : 'restaurant';
      _isPartner = r['is_partner'] == true;
      _hideAccounts = r['accounts_card_hidden'] == true;
      _hideSubscription = r['subscription_card_hidden'] == true;
      _bStart = DateTime.tryParse('${r['badge_starts_at'] ?? ''}')?.toLocal();
      _bEnd = DateTime.tryParse('${r['badge_ends_at'] ?? ''}')?.toLocal();
      _chipStart = DateTime.tryParse('${r['branch_chip_starts_at'] ?? ''}')
          ?.toLocal();
      _chipEnd = DateTime.tryParse('${r['branch_chip_ends_at'] ?? ''}')
          ?.toLocal();
      _planStart = DateTime.tryParse('${r['plan_badge_starts_at'] ?? ''}')
          ?.toLocal();
      _planEnd = DateTime.tryParse('${r['plan_badge_ends_at'] ?? ''}')
          ?.toLocal();
    }
    _loadCats();
  }

  Future<void> _loadCats() async {
    try {
      final types = await Api.i
          .list('store-types')
          .catchError((_) => <Map<String, dynamic>>[]);
      final cats = await Api.i.list('food-categories');
      var sel = <String>{};
      if (widget.r != null) {
        final links = await Api.i.restaurantCategoryLinks(
          widget.r!['id'] as String,
        );
        sel = links.map((l) => '${l['category_id']}').toSet();
      }
      if (mounted) {
        setState(() {
          _types = types;
          _storeTypeId ??=
              widget.r?['store_type_id'] as String? ?? _defaultTypeId();
          _cats = cats;
          _catSel
            ..clear()
            ..addAll(sel);
          _catOrig = sel;
        });
      }
    } catch (_) {}
  }

  /// النوع الافتراضي لمتجر جديد: أول نوع بالترتيب.
  String? _defaultTypeId() {
    if (_types.isEmpty) return null;
    return '${_types.first['id']}';
  }

  /// التصنيفات التابعة لنوع المتجر المختار بس.
  List<Map<String, dynamic>> get _visCats => _cats
      .where(
        (c) =>
            _storeTypeId == null ||
            '${c['store_type_id'] ?? ''}' == _storeTypeId,
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final isNew = widget.r == null;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isNew ? kStoreNew : kStoreEdit,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                    tooltip: kClose,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  kRequiredFieldsTip,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Section(
                      kBasicsSection,
                      Icons.storefront_outlined,
                      [
                        _f(kStoreNameLabel, _name, kStoreNameTip),
                        _f(
                          kBranch,
                          _branch,
                          kStoreBranchTip,
                          hint: kExampleBranch,
                          maxLength: 60,
                        ),
                        _f(
                          kPhone,
                          _phone,
                          kStorePhoneTip,
                          ltr: true,
                          kb: TextInputType.phone,
                        ),
                      ],
                      step: 1,
                      hint: kStoreBasicsTip,
                    ),
                    _deliverySection(),
                    _Section(
                      kTaxonomySection,
                      Icons.category_outlined,
                      [
                        DropdownButtonFormField<String>(
                          initialValue:
                              _types.any((t) => '${t['id']}' == _storeTypeId)
                              ? _storeTypeId
                              : null,
                          decoration: const InputDecoration(
                            labelText: kStoreTypeLabel,
                          ),
                          items: [
                            for (final t in _types)
                              DropdownMenuItem(
                                value: '${t['id']}',
                                child: Text(
                                  '${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : kClosedSuffix}',
                                ),
                              ),
                          ],
                          onChanged: _busy
                              ? null
                              : (v) => setState(() {
                                  _storeTypeId = v;
                                  // شيل من الاختيارات أي تصنيف مش تابع للنوع الجديد
                                  final allowed = _visCats
                                      .map((c) => '${c['id']}')
                                      .toSet();
                                  _catSel.retainWhere(
                                    (id) => allowed.contains(id),
                                  );
                                }),
                        ),
                        _h(kStoreTypeTip),
                        const SizedBox(height: 12),
                        _sub(kCategories),
                        if (_cats.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Text(
                              kStoreNoSubCategories,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: Colors.black54,
                              ),
                            ),
                          )
                        else if (_visCats.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Text(
                              kNoSubCategoriesForType,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: Colors.black54,
                              ),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final c in _visCats)
                                  FilterChip(
                                    selected: _catSel.contains('${c['id']}'),
                                    onSelected: _busy
                                        ? null
                                        : (v) => setState(() {
                                            final id = '${c['id']}';
                                            if (v) {
                                              _catSel.add(id);
                                            } else {
                                              _catSel.remove(id);
                                            }
                                          }),
                                    label: Text(
                                      '${c['name_ar'] ?? c['name_en'] ?? c['label']}',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                      step: 3,
                      collapsed: !isNew,
                      hint: kStoreCategoriesTip,
                    ),
                    _Section(
                      kStoreLocation,
                      Icons.place_outlined,
                      [
                        _f(
                          kGovernorateLabel,
                          _gov,
                          kGovernorateWriteTip,
                          hint: kExampleAlexandria,
                          maxLength: 80,
                        ),
                        _f(
                          kArea,
                          _area,
                          kStoreAreaTip,
                          hint: kExampleSmouha,
                          maxLength: 80,
                        ),
                        _f(kAddressDetails, _addr, kStoreAddressTip),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: Text(
                            kStoreAddressNote,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.5,
                              color: kAmberInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      step: 4,
                      collapsed: !isNew,
                      hint: kStoreAddressLabel,
                    ),
                    _Section(
                      kImages,
                      Icons.image_outlined,
                      [
                        _label(kLogoLabel, kLogoImageTip),
                        ImageField(
                          controller: _logo,
                          restaurantId: widget.r?['id'] as String?,
                          kind: 'logo',
                          pending: _logoPend,
                          label: kLogo,
                        ),
                        const SizedBox(height: 18),
                        _label(kCoverImage, kCoverImageTip),
                        ImageField(
                          controller: _cover,
                          restaurantId: widget.r?['id'] as String?,
                          kind: 'cover',
                          pending: _coverPend,
                          label: kCover,
                        ),
                        const SizedBox(height: 10),
                      ],
                      step: 5,
                      collapsed: !isNew,
                      hint: kStoreImagesTip,
                    ),
                    _Section(
                      kOnStoreCard,
                      Icons.local_offer_outlined,
                      [
                        _sub(kBadge),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            kBadgeEnable,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(kBadgeOffTip),
                          value: _bOn,
                          onChanged: (v) => setState(() => _bOn = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            kShowPlanBadge,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(kPlanBadgeTip),
                          value: _showPlan,
                          onChanged: (v) => setState(() => _showPlan = v),
                        ),
                        _dt(
                          kPlanBadgeStart,
                          _planStart,
                          kPlanBadgeStartsTip,
                          (v) => _planStart = v,
                        ),
                        _dt(
                          kPlanBadgeEnd,
                          _planEnd,
                          kPlanBadgeEndsTip,
                          (v) => _planEnd = v,
                        ),
                        const SizedBox(height: 8),
                        _badgePreview(),
                        _dt(
                          kBadgeStart,
                          _bStart,
                          kBadgeStartsTip,
                          (v) => _bStart = v,
                        ),
                        _dt(kBadgeEnd, _bEnd, kBadgeEndsTip, (v) => _bEnd = v),
                        _f(
                          kBadgeTextAr,
                          _bAr,
                          kBadgeTextTip,
                          maxLength: 20,
                          onChanged: (_) => setState(() {}),
                          hint: kNew,
                        ),
                        _f(
                          'Badge text (English)',
                          _bEn,
                          kBadgeTextEnTip,
                          maxLength: 20,
                          ltr: true,
                        ),
                        BadgeStyleControls(
                          bgColor: _bColor,
                          bgOpacity: _bOpacity,
                          onBgOpacity: (v) => setState(() => _bOpacity = v),
                          textColor: _bFg,
                          fontWeight: _bWeight,
                          onFontWeight: (v) => setState(() => _bWeight = v),
                          defaultBgHex: _defaultBadgeHex,
                          defaultFgHex: _badgeAutoFg(),
                          previewText: _bAr.text.trim().isEmpty
                              ? kNew
                              : _bAr.text.trim(),
                          bgPresets: const [
                            '#E4570F',
                            '#E53935',
                            '#FB8C00',
                            '#FDD835',
                            '#43A047',
                            '#1E88E5',
                            '#8E24AA',
                            '#212121',
                          ],
                          onChanged: () => setState(() {}),
                        ),
                        const Divider(height: 28),
                        _sub(kAd),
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
                          bgOpacity: _chipBgOpacity,
                          onBgOpacity: (v) =>
                              setState(() => _chipBgOpacity = v),
                          textColor: _chipColor,
                          fontWeight: _chipWeight,
                          onFontWeight: (v) => setState(() => _chipWeight = v),
                          defaultBgHex: _defaultChipBgHex,
                          defaultFgHex: _defaultChipFgHex,
                          onChanged: () => setState(() {}),
                        ),
                        _dt(
                          kAdStart,
                          _chipStart,
                          kAdStartsTip,
                          (v) => _chipStart = v,
                        ),
                        _dt(kAdEnd, _chipEnd, kAdEndsTip, (v) => _chipEnd = v),
                      ],
                      step: 6,
                      collapsed: !isNew,
                      hint: kBadgeAndAdTip,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _busy ? null : _save,
                      child: Text(_busy ? kSavingNow : kSave),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(88, 48),
                    ),
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context, false),
                    child: const Text(kAuditActionCancel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
