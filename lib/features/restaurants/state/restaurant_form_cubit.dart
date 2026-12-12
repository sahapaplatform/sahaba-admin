import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/core.dart';

const Object _unset = Object();

/// نصوص كل حقول فورم المتجر، بتتجمّع من الكونترولرز فى الويدجت وبتتبعت للكوبيت.
class RestaurantFormDraft {
  final String name, phone, address, logoUrl, coverUrl, branch, gov, area;
  final String dtMin, dtMax, minOrder, gwFeePct, gwFeeFixed, taxPct, feeBase, feePerKm, maxKm;
  final String badgeAr, badgeEn, badgeColor, badgeFg, chipAr, chipEn, chipColor, chipBg;
  const RestaurantFormDraft({
    required this.name,
    required this.phone,
    required this.address,
    required this.logoUrl,
    required this.coverUrl,
    required this.branch,
    required this.gov,
    required this.area,
    required this.dtMin,
    required this.dtMax,
    required this.minOrder,
    required this.gwFeePct,
    required this.gwFeeFixed,
    required this.taxPct,
    required this.feeBase,
    required this.feePerKm,
    required this.maxKm,
    required this.badgeAr,
    required this.badgeEn,
    required this.badgeColor,
    required this.badgeFg,
    required this.chipAr,
    required this.chipEn,
    required this.chipColor,
    required this.chipBg,
  });
}

/// نتيجة الحفظ: خطأ قاتل واحد، أو رسائل تحذير غير قاتلة.
class SaveResult {
  final String? error;
  final List<String> warnings;
  /// أخطاء مربوطة بحقل معيّن (مفتاح الحقل ← الرسالة) عشان الشاشة تعلّم الحقل نفسه.
  /// `error` بيفضل أول رسالة بنفس ترتيب التحقق القديم، فالنص اللي بيتعرض ما اتغيرش.
  final Map<String, String> fields;
  /// أكواد المتجر الجديد (لوحة التاجر + الاستقبال) — بترجع مرة واحدة بس مع الإنشاء.
  final Map<String, dynamic>? codes;
  const SaveResult.ok([this.warnings = const [], this.codes])
      : error = null,
        fields = const {};
  const SaveResult.fail(this.error)
      : warnings = const [],
        fields = const {},
        codes = null;
  SaveResult.fields(Map<String, String> f)
      : error = f.isEmpty ? null : f.values.first,
        warnings = const [],
        fields = Map.unmodifiable(f),
        codes = null;
  bool get ok => error == null;
}

/// حالة فورم المتجر: النوع والتصنيفات، الشارات والإعلان، التوصيل والفلوس، ودبوس الموقع.
class RestaurantFormState extends Equatable {
  final List<Map<String, dynamic>> types;
  final List<Map<String, dynamic>> cats;
  final String? storeTypeId;
  final Set<String> catSel;
  final Set<String> catOrig;
  final bool busy;
  final bool linkBusy;
  final bool badgeOn;
  final bool showPlanBadge;
  final double badgeOpacity;
  final double chipOpacity;
  final int badgeWeight;
  final int chipWeight;
  final String deliveryBy;
  final bool isPartner;
  final bool hideAccounts;

  /// المتجر يقدر ينشئ حملة إعلانية (ads_enabled). الدالة `ads_create_campaign`
  /// بترفض بـADS_NOT_ENABLED لو مقفول. مش بيوقف حملة شغالة — بيمنع إنشاء واحدة
  /// جديدة بس (ads_pick مش بتقرأ العمود ده).
  final bool adsEnabled;

  /// حقول التوصيل (الرسم الثابت/سعر الكيلو/أقصى مسافة) ظاهرة للتاجر في تطبيقه
  /// (show_delivery_to_merchant). مقفول = التاجر مش بيشوفهم ومش بيقدر يعدّلهم،
  /// والتعديل من لوحة الأدمن بس. الافتراضي في الداتابيز false.
  final bool showDeliveryToMerchant;

  /// المتجر بيوصّل للعميل (accepts_delivery). مقفول = استلام من الفرع بس،
  /// وموقع العميل مش بيعرض اختيار التوصيل ولا سعره.
  final bool acceptsDelivery;
  final bool hideSubscription;
  final DateTime? badgeStart;
  final DateTime? badgeEnd;
  final DateTime? chipStart;
  final DateTime? chipEnd;
  final DateTime? planStart;
  final DateTime? planEnd;
  final LatLng? pin;
  final Set<String> openSections;

  const RestaurantFormState({
    this.types = const [],
    this.cats = const [],
    this.storeTypeId,
    this.catSel = const {},
    this.catOrig = const {},
    this.busy = false,
    this.linkBusy = false,
    this.badgeOn = false,
    this.showPlanBadge = false,
    this.badgeOpacity = 100,
    this.chipOpacity = 100,
    this.badgeWeight = 700,
    this.chipWeight = 800,
    this.deliveryBy = 'restaurant',
    this.isPartner = false,
    this.hideAccounts = false,
    this.adsEnabled = true,
    this.acceptsDelivery = true,
    this.showDeliveryToMerchant = false,
    this.hideSubscription = false,
    this.badgeStart,
    this.badgeEnd,
    this.chipStart,
    this.chipEnd,
    this.planStart,
    this.planEnd,
    this.pin,
    this.openSections = const {},
  });

  /// التصنيفات التابعة لنوع المتجر المختار بس.
  List<Map<String, dynamic>> get visCats => cats
      .where((c) => storeTypeId == null || '${c['store_type_id'] ?? ''}' == storeTypeId)
      .toList();

  bool isOpen(String title, {bool collapsed = false}) => openSections.contains(title) || (!collapsed && !openSections.contains('!$title'));

  RestaurantFormState copyWith({
    List<Map<String, dynamic>>? types,
    List<Map<String, dynamic>>? cats,
    Object? storeTypeId = _unset,
    Set<String>? catSel,
    Set<String>? catOrig,
    bool? busy,
    bool? linkBusy,
    bool? badgeOn,
    bool? showPlanBadge,
    double? badgeOpacity,
    double? chipOpacity,
    int? badgeWeight,
    int? chipWeight,
    String? deliveryBy,
    bool? isPartner,
    bool? hideAccounts,
    bool? adsEnabled,
    bool? acceptsDelivery,
    bool? showDeliveryToMerchant,
    bool? hideSubscription,
    Object? badgeStart = _unset,
    Object? badgeEnd = _unset,
    Object? chipStart = _unset,
    Object? chipEnd = _unset,
    Object? planStart = _unset,
    Object? planEnd = _unset,
    Object? pin = _unset,
    Set<String>? openSections,
  }) =>
      RestaurantFormState(
        types: types ?? this.types,
        cats: cats ?? this.cats,
        storeTypeId: identical(storeTypeId, _unset) ? this.storeTypeId : storeTypeId as String?,
        catSel: catSel ?? this.catSel,
        catOrig: catOrig ?? this.catOrig,
        busy: busy ?? this.busy,
        linkBusy: linkBusy ?? this.linkBusy,
        badgeOn: badgeOn ?? this.badgeOn,
        showPlanBadge: showPlanBadge ?? this.showPlanBadge,
        badgeOpacity: badgeOpacity ?? this.badgeOpacity,
        chipOpacity: chipOpacity ?? this.chipOpacity,
        badgeWeight: badgeWeight ?? this.badgeWeight,
        chipWeight: chipWeight ?? this.chipWeight,
        deliveryBy: deliveryBy ?? this.deliveryBy,
        isPartner: isPartner ?? this.isPartner,
        hideAccounts: hideAccounts ?? this.hideAccounts,
        adsEnabled: adsEnabled ?? this.adsEnabled,
        acceptsDelivery: acceptsDelivery ?? this.acceptsDelivery,
        showDeliveryToMerchant: showDeliveryToMerchant ?? this.showDeliveryToMerchant,
        hideSubscription: hideSubscription ?? this.hideSubscription,
        badgeStart: identical(badgeStart, _unset) ? this.badgeStart : badgeStart as DateTime?,
        badgeEnd: identical(badgeEnd, _unset) ? this.badgeEnd : badgeEnd as DateTime?,
        chipStart: identical(chipStart, _unset) ? this.chipStart : chipStart as DateTime?,
        chipEnd: identical(chipEnd, _unset) ? this.chipEnd : chipEnd as DateTime?,
        planStart: identical(planStart, _unset) ? this.planStart : planStart as DateTime?,
        planEnd: identical(planEnd, _unset) ? this.planEnd : planEnd as DateTime?,
        pin: identical(pin, _unset) ? this.pin : pin as LatLng?,
        openSections: openSections ?? this.openSections,
      );

  @override
  List<Object?> get props => [
        types,
        cats,
        storeTypeId,
        catSel,
        catOrig,
        busy,
        linkBusy,
        badgeOn,
        showPlanBadge,
        badgeOpacity,
        chipOpacity,
        badgeWeight,
        chipWeight,
        deliveryBy,
        isPartner,
        hideAccounts,
        // `adsEnabled` كان ناقص من هنا، فـ`copyWith(adsEnabled:)` كان بيرجّع حالة
        // مساوية للحالة القديمة و`Cubit.emit` بيرجع بدري من غير ما يبعت حاجة —
        // فسويتش الإعلانات ما كانش بيتقلب على الشاشة، والحفظ كان بيبعت القيمة القديمة.
        adsEnabled,
        acceptsDelivery,
        showDeliveryToMerchant,
        hideSubscription,
        badgeStart,
        badgeEnd,
        chipStart,
        chipEnd,
        planStart,
        planEnd,
        pin,
        openSections,
      ];
}

/// كل منطق فورم المتجر: تحميل الأنواع والتصنيفات، الشارات، التوصيل، وحفظ المتجر.
class RestaurantFormCubit extends Cubit<RestaurantFormState> {
  RestaurantFormCubit(Map<String, dynamic>? existing) : super(_initial(existing));

  /// محافظات ومناطق المنصة، بتتحمّل مع الـtaxonomy عشان الحفظ يربط
  /// المحافظة/المنطقة بالـid مش بالاسم بس.
  List<Map<String, dynamic>> _govs = const [];
  List<Map<String, dynamic>> _areas = const [];

  /// نفس قيم البداية اللى كانت فى initState بالحرف.
  static RestaurantFormState _initial(Map<String, dynamic>? r) {
    if (r == null) {
      // نفس الافتراضي القديم: شارة "جديد" لمدة 30 يوم من دلوقتي
      final n = DateTime.now();
      final start = DateTime(n.year, n.month, n.day, n.hour, n.minute);
      return RestaurantFormState(badgeOn: true, badgeStart: start, badgeEnd: start.add(const Duration(days: 30)));
    }
    DateTime? at(String k) => DateTime.tryParse('${r[k] ?? ''}')?.toLocal();
    return RestaurantFormState(
      // قسم «على كارت المتجر» بيتفتح مرة واحدة من الأول لما مفتاح الإعلانات
      // يبقى مقفول، عشان المفتاح مايفضلش مستخبي جوه قسم مقفول. بعد كده
      // المستخدم يفتحه ويقفله براحته.
      openSections: r['ads_enabled'] == true ? const <String>{} : const <String>{kOnStoreCard},
      badgeOn: r['badge_enabled'] == true,
      showPlanBadge: r['show_plan_badge'] == true,
      deliveryBy: r['delivery_by'] == 'sahaba' ? 'sahaba' : 'restaurant',
      isPartner: r['is_partner'] == true,
      hideAccounts: r['accounts_card_hidden'] == true,
      // العمود not null في الداتابيز وجاي من الـAPI (admin.ts) — بنقراه زي ما هو
      // ومابنغيّرش قيمة أي متجر موجود.
      adsEnabled: r['ads_enabled'] == true,
      // العمود في الداتابيز افتراضيه true؛ أي قيمة غير false معناها بيوصّل.
      acceptsDelivery: r['accepts_delivery'] != false,
      // مفيش افتراضي من عندنا: العمود في الداتابيز not null default false،
      // وأي قيمة غير true معناها مقفول (ولو الحقل رجع ناقص تفضل false).
      showDeliveryToMerchant: r['show_delivery_to_merchant'] == true,
      hideSubscription: r['subscription_card_hidden'] == true,
      badgeStart: at('badge_starts_at'),
      badgeEnd: at('badge_ends_at'),
      chipStart: at('branch_chip_starts_at'),
      chipEnd: at('branch_chip_ends_at'),
      planStart: at('plan_badge_starts_at'),
      planEnd: at('plan_badge_ends_at'),
      storeTypeId: r['store_type_id'] as String?,
      pin: (r['lat'] is num && r['lng'] is num)
          ? LatLng((r['lat'] as num).toDouble(), (r['lng'] as num).toDouble())
          : null,
    );
  }

  /// تحميل الأنواع والتصنيفات وروابط تصنيفات المتجر.
  Future<void> loadTaxonomy(Map<String, dynamic>? existing) async {
    try {
      final types = await Api.i.list('store-types').catchError((_) => <Map<String, dynamic>>[]);
      final cats = await Api.i.list('food-categories');
      try {
        final g = await Api.i.get('governorates') as Map;
        _govs = (g['governorates'] as List).cast<Map<String, dynamic>>();
      } catch (_) {}
      try {
        final a = await Api.i.get('areas') as Map;
        _areas = ((a['items'] ?? a['areas'] ?? []) as List).cast<Map<String, dynamic>>();
      } catch (_) {}
      var sel = <String>{};
      if (existing != null) {
        final links = await Api.i.restaurantCategoryLinks(existing['id'] as String);
        sel = links.map((l) => '${l['category_id']}').toSet();
      }
      emit(state.copyWith(
        types: types,
        storeTypeId: state.storeTypeId ?? existing?['store_type_id'] as String? ?? (types.isEmpty ? null : '${types.first['id']}'),
        cats: cats,
        catSel: sel,
        catOrig: sel,
      ));
    } catch (_) {}
  }

  void setStoreType(String? v) {
    final next = state.copyWith(storeTypeId: v);
    // شيل من الاختيارات أي تصنيف مش تابع للنوع الجديد
    final allowed = next.visCats.map((c) => '${c['id']}').toSet();
    emit(next.copyWith(catSel: {...next.catSel}..retainWhere((id) => allowed.contains(id))));
  }

  void setCategory(String id, bool selected) {
    final next = {...state.catSel};
    if (selected) {
      next.add(id);
    } else {
      next.remove(id);
    }
    emit(state.copyWith(catSel: next));
  }

  /// بيفتح القسم من غير ما يقلبه: الشاشة بتحتاجه لما حقل جوه قسم مقفول يطلع ناقص.
  void openSection(String title) {
    if (state.isOpen(title, collapsed: true)) return;
    emit(state.copyWith(openSections: {...state.openSections, title}..remove('!$title')));
  }

  void toggleSection(String title, {bool collapsed = false}) {
    final open = {...state.openSections};
    final isOpen = open.contains(title) || (!collapsed && !open.contains('!$title'));
    if (isOpen) {
      open.remove(title);
      open.add('!$title');
    } else {
      open.remove('!$title');
      open.add(title);
    }
    emit(state.copyWith(openSections: open));
  }

  void setBadgeOn(bool v) => emit(state.copyWith(badgeOn: v));
  void setShowPlanBadge(bool v) => emit(state.copyWith(showPlanBadge: v));
  void setBadgeOpacity(double v) => emit(state.copyWith(badgeOpacity: v));
  void setChipOpacity(double v) => emit(state.copyWith(chipOpacity: v));
  void setBadgeWeight(int v) => emit(state.copyWith(badgeWeight: v));
  void setChipWeight(int v) => emit(state.copyWith(chipWeight: v));
  void setAdsEnabled(bool v) => emit(state.copyWith(adsEnabled: v));

  void setHideAccounts(bool v) => emit(state.copyWith(hideAccounts: v));

  void setAcceptsDelivery(bool v) => emit(state.copyWith(acceptsDelivery: v));

  void setShowDeliveryToMerchant(bool v) => emit(state.copyWith(showDeliveryToMerchant: v));
  void setHideSubscription(bool v) => emit(state.copyWith(hideSubscription: v));
  void setBadgeStart(DateTime? v) => emit(state.copyWith(badgeStart: v));
  void setBadgeEnd(DateTime? v) => emit(state.copyWith(badgeEnd: v));
  void setChipStart(DateTime? v) => emit(state.copyWith(chipStart: v));
  void setChipEnd(DateTime? v) => emit(state.copyWith(chipEnd: v));
  void setPlanStart(DateTime? v) => emit(state.copyWith(planStart: v));
  void setPlanEnd(DateTime? v) => emit(state.copyWith(planEnd: v));
  void setPin(LatLng v) => emit(state.copyWith(pin: v));

  void setPartner(bool v) =>
      emit(state.copyWith(isPartner: v, deliveryBy: v ? 'sahaba' : state.deliveryBy));

  void setDeliveryBy(String? v) => emit(state.copyWith(deliveryBy: v ?? 'restaurant'));

  /// فكّ رابط خرائط جوجل وتحويله لنقطة. بيرجع رسالة للعرض أو null.
  /// (نجح؟، رسالة للعرض) — أو null لو الحقل فاضي.
  Future<(bool, String)?> resolveLink(String url) async {
    final text = url.trim();
    if (text.isEmpty) return null;
    emit(state.copyWith(linkBusy: true));
    try {
      final j = await Api.i.post('geo/resolve', {'url': text}) as Map;
      emit(state.copyWith(pin: LatLng((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble())));
      return (true, kLocationResolved);
    } catch (e) {
      return (false, errText(e));
    } finally {
      emit(state.copyWith(linkBusy: false));
    }
  }

  /// الحفظ: تحقق، إنشاء/تحديث، رفع الصور، ومزامنة التصنيفات.
  Future<SaveResult> save(
    RestaurantFormDraft d, {
    required Map<String, dynamic>? existing,
    PendingImage? logoPend,
    PendingImage? coverPend,
  }) async {
    // أول تلات حقول إلزامية بتتجمّع مع بعض عشان الشاشة تعلّم كل اللي ناقص مرة واحدة،
    // والرسالة المعروضة تفضل أول واحدة بنفس الترتيب القديم.
    final missing = <String, String>{};
    if (d.name.trim().isEmpty) missing['name'] = kStoreNameEmpty;
    if (d.gov.trim().isEmpty) missing['gov'] = kGovernorateEmpty;
    if (state.types.isNotEmpty && state.storeTypeId == null) missing['storeType'] = kPickStoreType;
    if (missing.isNotEmpty) return SaveResult.fields(missing);
    final tMin = int.tryParse(d.dtMin.trim());
    final tMax = int.tryParse(d.dtMax.trim());
    if ((d.dtMin.trim().isNotEmpty && tMin == null) ||
        (d.dtMax.trim().isNotEmpty && tMax == null) ||
        (tMin == null) != (tMax == null)) {
      return const SaveResult.fail(kDeliveryTimeInvalid);
    }
    if (tMin != null && tMax != null && tMax < tMin) return const SaveResult.fail(kDeliveryTimeMaxInvalid);
    final base = num.tryParse(d.feeBase.trim());
    final per = num.tryParse(d.feePerKm.trim().isEmpty ? '0' : d.feePerKm.trim());
    final maxKm = num.tryParse(d.maxKm.trim());
    if (base == null || base < 0 || per == null || per < 0) return const SaveResult.fail(kDeliveryPriceInvalid);
    if (maxKm == null || maxKm <= 0 || maxKm > 100) return const SaveResult.fail(kStoreMaxKmInvalid);
    final minO = d.minOrder.trim().isEmpty ? null : num.tryParse(d.minOrder.trim());
    if (d.minOrder.trim().isNotEmpty && (minO == null || minO < 0)) {
      return const SaveResult.fail(kStoreMinOrderInvalid);
    }
    for (final p in [
      [state.badgeStart, state.badgeEnd, kBadge],
      [state.chipStart, state.chipEnd, kAd],
      [state.planStart, state.planEnd, kPlanBadge],
    ]) {
      if (p[0] != null && p[1] != null && !(p[1] as DateTime).isAfter(p[0] as DateTime)) {
        return SaveResult.fail('${p[2]}: وقت النهاية لازم يكون بعد وقت البداية');
      }
    }
    final bcErr = BadgeStyleControls.colorError(d.badgeColor, kBadgeColor);
    if (bcErr != null) return SaveResult.fail(bcErr);
    final bFgErr = BadgeStyleControls.colorError(d.badgeFg, kBadgeTextColor);
    if (bFgErr != null) return SaveResult.fail(bFgErr);
    final chipFgErr = BadgeStyleControls.colorError(d.chipColor, kAdTextColor);
    if (chipFgErr != null) return SaveResult.fail(chipFgErr);
    final chipBgErr = BadgeStyleControls.colorError(d.chipBg, kAdBgColor);
    if (chipBgErr != null) return SaveResult.fail(chipBgErr);

    final chipFg = BadgeStyleControls.finalFg(d.chipColor);
    final finalChipBg = BadgeStyleControls.finalBg(d.chipBg, state.chipOpacity, defaultChipBgHex);
    final finalColor = BadgeStyleControls.finalBg(d.badgeColor, state.badgeOpacity, defaultBadgeHex);
    final finalBadgeFg = BadgeStyleControls.finalFg(d.badgeFg)?.toUpperCase();
    String? nz(String v) => v.trim().isEmpty ? null : v.trim();
    // ربط المحافظة/المنطقة: بنحلّل الاسم لـid من قوايم المنصة. لو الاسم مش
    // متطابق، بنحتفظ بالـid المخزّن بدل ما نصفّره: تصفيره كان بيرجّع سعر
    // التوصيل لأعلى قيمة بصمت (باج اتصلّح 2026-12-08).
    final prevGovText = (existing?['governorate_text'] ?? '').toString().trim();
    final prevAreaText = (existing?['area_text'] ?? '').toString().trim();
    final govId = governorateIdFor(
      _govs,
      d.gov,
      fallback: (d.gov.trim() == prevGovText) ? ((existing?['governorate_id'] as num?)?.toInt()) : null,
    );
    final areaId = areaIdFor(
      _areas,
      d.area,
      governorateId: govId,
      fallback: (d.area.trim() == prevAreaText) ? (existing?['area_id'] as String?) : null,
    );
    final body = {
      'badge_enabled': state.badgeOn,
      'show_plan_badge': state.showPlanBadge,
      'badge_starts_at': state.badgeStart?.toUtc().toIso8601String(),
      'badge_ends_at': state.badgeEnd?.toUtc().toIso8601String(),
      'branch_chip_starts_at': state.chipStart?.toUtc().toIso8601String(),
      'branch_chip_ends_at': state.chipEnd?.toUtc().toIso8601String(),
      'plan_badge_starts_at': state.planStart?.toUtc().toIso8601String(),
      'plan_badge_ends_at': state.planEnd?.toUtc().toIso8601String(),
      'badge_text_ar': nz(d.badgeAr),
      'badge_text_en': nz(d.badgeEn),
      'badge_color': finalColor,
      'badge_text_color': finalBadgeFg,
      'badge_font_weight': state.badgeWeight,
      'branch_name': nz(d.branch),
      'branch_chip_text_ar': nz(d.chipAr),
      'branch_chip_text_en': nz(d.chipEn),
      'branch_chip_font_weight': state.chipWeight,
      'branch_chip_text_color': chipFg,
      'branch_chip_bg_color': finalChipBg,
      'store_type_id': state.storeTypeId,
      'lat': state.pin?.latitude,
      'lng': state.pin?.longitude,
      'delivery_base_fee': base,
      'delivery_per_km': per,
      'delivery_max_km': maxKm,
      'delivery_by': state.isPartner ? 'sahaba' : state.deliveryBy,
      'is_partner': state.isPartner,
      'accepts_delivery': state.acceptsDelivery,
      'show_delivery_to_merchant': state.showDeliveryToMerchant,
      'ads_enabled': state.adsEnabled,
      'accounts_card_hidden': state.hideAccounts,
      'subscription_card_hidden': state.hideSubscription,
      'gateway_fee_pct': num.tryParse(d.gwFeePct.trim()),
      'gateway_fee_fixed': num.tryParse(d.gwFeeFixed.trim()),
      'tax_pct': num.tryParse(d.taxPct.trim()),
      'delivery_time_min': tMin,
      'delivery_time_max': tMax,
      'min_order': minO,
      'name': d.name.trim(),
      'phone': nz(d.phone),
      'address': nz(d.address),
      'logo_url': nz(d.logoUrl),
      'governorate_text': nz(d.gov),
      'area_text': nz(d.area),
      'governorate_id': govId,
      'area_id': areaId,
      'cover_url': nz(d.coverUrl),
    };
    emit(state.copyWith(busy: true));
    final warnings = <String>[];
    Map<String, dynamic>? newCodes;
    try {
      if (existing == null) {
        final created = await Api.i.create('restaurants', body, onCodes: (c) => newCodes = c);
        final id = created['id'] as String;
        final up = <String, dynamic>{};
        try {
          if (logoPend?.image != null) {
            up['logo_url'] = await Api.i.uploadImage(id, 'logo', logoPend!.image!.ext, logoPend.image!.bytes);
          }
          if (coverPend?.image != null) {
            up['cover_url'] = await Api.i.uploadImage(id, 'cover', coverPend!.image!.ext, coverPend.image!.bytes);
          }
          if (up.isNotEmpty) await Api.i.update('restaurants', id, up);
        } catch (_) {
          warnings.add(kStoreSavedImageFailed);
        }
        if (!await _syncCats(id)) warnings.add(kStoreSavedCategoriesFailed);
      } else {
        await Api.i.update('restaurants', existing['id'] as String, body);
        if (!await _syncCats(existing['id'] as String)) warnings.add(kStoreSavedCategoriesFailed);
      }
      return SaveResult.ok(warnings, newCodes);
    } catch (e) {
      emit(state.copyWith(busy: false));
      return SaveResult.fail(errText(e));
    }
  }

  Future<bool> _syncCats(String rid) async {
    try {
      for (final cid in state.catSel.difference(state.catOrig)) {
        await Api.i.linkCategory(rid, cid);
      }
      for (final cid in state.catOrig.difference(state.catSel)) {
        await Api.i.unlinkCategory(rid, cid);
      }
      emit(state.copyWith(catOrig: Set.of(state.catSel)));
      Api.i.clearCache();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// ألوان الشارة/الإعلان الافتراضية (كانت ثوابت فى الويدجت واتنقلت هنا مع منطق الحفظ).
const String defaultChipBgHex = '#F0F1F0';
const String defaultChipFgHex = '#121514';
const String defaultBadgeHex = '#E4570F';

/// بيدوّر على محافظة بالاسم العربي أو الإنجليزي ويرجّع الـid بتاعها.
/// مش لاقيها = يرجّع [fallback] (القيمة المخزّنة) بدل ما يرجّع null.
int? governorateIdFor(List<Map<String, dynamic>> govs, String text, {int? fallback}) {
  final t = text.trim();
  if (t.isEmpty) return fallback;
  for (final g in govs) {
    final ar = (g['name_ar'] ?? '').toString().trim();
    final en = (g['name_en'] ?? '').toString().trim();
    if (ar == t || (en.isNotEmpty && en.toLowerCase() == t.toLowerCase())) {
      final id = g['id'];
      return id is num ? id.toInt() : fallback;
    }
  }
  return fallback;
}

/// نفس الحكاية للمنطقة، وبيفضّل المنطقة اللي تحت نفس المحافظة.
String? areaIdFor(
  List<Map<String, dynamic>> areas,
  String text, {
  int? governorateId,
  String? fallback,
}) {
  final t = text.trim();
  if (t.isEmpty) return fallback;
  Map<String, dynamic>? loose;
  for (final a in areas) {
    final ar = (a['name_ar'] ?? '').toString().trim();
    final en = (a['name_en'] ?? '').toString().trim();
    final match = ar == t || (en.isNotEmpty && en.toLowerCase() == t.toLowerCase());
    if (!match) continue;
    final gid = a['governorate_id'];
    if (governorateId != null && gid is num && gid.toInt() == governorateId) return a['id'] as String?;
    loose ??= a;
  }
  return loose?['id'] as String? ?? fallback;
}
