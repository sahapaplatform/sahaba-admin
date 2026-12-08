import 'dart:convert';

import '../../../core/constants/app_strings.dart';

/// ترجمة أكواد سجل العمليات لكلام عربي.
///
/// الكود جاي من الداتابيز بصيغة `entity_verb` (مثال `merchant_code_rotated`)،
/// والكود بيتقسّم على `_` وكل جزء بيتترجم لوحده. كده أي عملية جديدة بتطلع عربي
/// من غير ما نضيف سطر لكل واحدة، ومفيش كود إنجليزي بيوصل للأدمن.
const _verbs = {
  'created': kAdd,
  'updated': kEdit,
  'deleted': kDelete,
  'linked': kAuditActionLink,
  'unlinked': kAuditActionUnlink,
  'activated': kAuditActionActivate,
  'deactivated': kAuditActionStop,
  'cancelled': kAuditActionCancel,
  'canceled': kAuditActionCancel,
  'rotated': 'تدوير',
  'changed': 'تغيير',
  'confirmed': 'تأكيد',
  'rejected': 'رفض',
  'approved': 'موافقة',
  'requested': 'طلب',
  'assigned': 'تعيين',
  'moved': 'نقل',
  'restored': 'استرجاع',
  'archived': 'أرشفة',
  'reissued': 'إعادة إصدار',
  'purged': 'مسح',
  'truncated': 'تفريغ',
  'blocked': 'حظر',
  'expired': 'انتهاء',
  'paid': 'دفع',
  'refunded': 'استرداد',
  'delivered': 'تسليم',
  'failed': 'فشل',
  'verified': 'تحقق',
  'allowed': 'سماح',
  'charged': 'تحصيل',
  'queued': 'في الانتظار',
  'finished': 'انتهاء',
  'closed': 'إغلاق',
  'removed': 'إزالة',
  'reissued_': 'إعادة إصدار',
};

/// كل كلمة بتظهر في أكواد audit_logs، بمعناها العربي. الكود بيتقسّم على `_`
/// وكل جزء بيتترجم لوحده، فالعمليات اللي لسه ما شفناهاش بتطلع عربي مفهومة.
const _words = <String, String>{
  'merchant': 'التاجر',
  'reception': 'الاستقبال',
  'pickup': 'الاستلام',
  'delivery': 'التوصيل',
  'courier': 'المندوب',
  'admin': 'الأدمن',
  'customer': 'العميل',
  'system': 'النظام',
  'store': 'المتجر',
  'restaurant': 'متجر',
  'order': 'الطلب',
  'orders': 'الطلبات',
  'status': 'الحالة',
  'settings': 'الإعدادات',
  'payment': 'الدفع',
  'payments': 'المدفوعات',
  'pay': 'أجر',
  'anomaly': 'شذوذ',
  'received': 'استلام',
  'cancelled': 'ملغي',
  'mismatch': 'عدم تطابق',
  'currency': 'العملة',
  'amount': 'المبلغ',
  'campaign': 'حملة',
  'ads': 'إعلان',
  'category': 'تصنيف',
  'categories': 'التصنيفات',
  'price': 'سعر',
  'code': 'الكود',
  'codes': 'الأكواد',
  'hash': 'الهاش',
  'directly': 'مباشرة',
  'subscription': 'اشتراك',
  'sub': 'اشتراك',
  'billing': 'فاتورة',
  'settlement': 'تسوية',
  'refund': 'استرداد',
  'cash': 'كاش',
  'by': 'بواسطة',
  'manual': 'يدوي',
  'needs': 'يحتاج',
  'return': 'المرتجع',
  'km': 'الكيلو',
  'missing': 'ناقص',
  'zero': 'صفر',
  'duplicate': 'مكرر',
  'charge': 'تحصيل',
  'data': 'البيانات',
  'auto': 'تلقائي',
  'stale': 'قديم',
  'delete': 'حذف',
  'trip': 'رحلة',
  'none': 'بدون',
  'funding': 'تمويل',
  'discount': 'خصم',
  'discounts': 'الخصومات',
  'coupon': 'كوبون',
  'coupons': 'الكوبونات',
  'plan': 'خطة',
  'plans': 'الخطط',
  'menu': 'المنيو',
  'item': 'الصنف',
  'items': 'الأصناف',
  'modifier': 'إضافة',
  'modifiers': 'الإضافات',
  'area': 'المنطقة',
  'areas': 'المناطق',
  'zone': 'منطقة',
  'zones': 'المناطق',
  'type': 'النوع',
  'types': 'الأنواع',
  'phone': 'الرقم',
  'phones': 'الأرقام',
  'complaint': 'شكوى',
  'provider': 'المزوّد',
  'note': 'ملاحظة',
  'blocked': 'محظور',
};

/// أكواد معروفة بنص عربي محدد (قرار تقني بتاع الأدمن، مش ترجمة كلمة كلمة).
const _exactActions = <String, String>{
  'cancel_penalty_booked': 'تسجيل غرامة الإلغاء',
  'pickup_code_override': 'تجاوز كود الاستلام',
  'override_reason': 'سبب التجاوز',
};

const _adverbs = <String, String>{'directly': 'مباشرة'};

/// الحالة جوه details بتتترجم كمان، عشان «من pending إلى accepted» تبقى عربي.
const _statusAr = <String, String>{
  'pending': 'قيد الانتظار',
  'new': 'جديد',
  'accepted': 'مقبول',
  'preparing': 'قيد التحضير',
  'ready': 'جاهز',
  'on_the_way': 'في الطريق',
  'delivered': 'تم التسليم',
  'completed': 'مكتمل',
  'cancelled': 'ملغي',
  'canceled': 'ملغي',
  'rejected': 'مرفوض',
  'refunded': 'مسترد',
  'active': 'نشط',
  'expired': 'منتهي',
  'paused': 'موقوف',
  'paid': 'مدفوع',
  'unpaid': 'غير مدفوع',
  'failed': 'فشل',
};

String _statusText(Object? v) {
  final t = '${v ?? ''}'.trim();
  if (t.isEmpty) return '';
  return _statusAr[t] ?? t;
}

/// "merchant_code_rotated" ← «تدوير كود التاجر». مفيش كود إنجليزي بيرجع
/// للمستخدم: الكلمة اللي مش معروفة بتتشال، ولو الكود كله مش مفهوم بيبقى
/// «عملية إدارية» والكود الخام فى التلميح (infoTip) للأدمن بس.
String auditActionText(String a) {
  final exact = _exactActions[a];
  if (exact != null) return exact;
  final tokens = a.split('_').where((w) => w.isNotEmpty).toList();
  if (tokens.length < 2) return _verbs[a] ?? kAuditActionFallback;

  // ظرف في آخر الكود (directly) بيتأجل لآخر الجملة: «تغيير كود الاستقبال مباشرة».
  String? adverb;
  if (_adverbs.containsKey(tokens.last)) {
    adverb = _adverbs[tokens.removeLast()];
  }

  final verb = _verbs[tokens.last];
  if (verb == null) {
    final objs = _objects(tokens);
    return objs.isEmpty ? kAuditActionFallback : 'تغيير ${objs.join(' ')}';
  }
  final objs = _objects(tokens.sublist(0, tokens.length - 1));
  return [verb, ...objs, ?adverb].join(' ');
}

/// الأسماء بترجع بترتيب عربي (المضاف قبل المضاف إليه: code + merchant ←
/// «كود التاجر»)، والكلمة اللي في النص بتتشال منها «ال» عشان تبقى تركيبة سليمة.
List<String> _objects(List<String> tokens) {
  final rev = tokens.reversed.toList();
  final out = <String>[];
  for (var i = 0; i < rev.length; i++) {
    final w = _words[rev[i]] ?? _words[rev[i].replaceAll(RegExp(r's$'), '')];
    if (w == null) continue;
    final isLast = i == rev.length - 1;
    out.add(isLast || !w.startsWith('ال') ? w : w.substring(2));
  }
  return out;
}

String auditDetailsText(Map<String, dynamic> l) {
  final d = l['details'];
  if (d is! Map) return '';
  final parts = <String>[];
  // تغيير إعداد في platform_settings: {key, from, to} — المفتاح لازم يبان عشان
  // أحمد يعرف أنهي رقم اتغيّر، والقيمتين قبل وبعد.
  final key = '${d['key'] ?? ''}'.trim();
  if (key.isNotEmpty) {
    final kf = '${d['from'] ?? ''}'.trim();
    final kt = '${d['to'] ?? ''}'.trim();
    parts.add('$kAuditSettingChange${auditSettingName(key)}  •  '
        '$kAuditSettingFrom${kf.isEmpty ? '—' : kf} '
        '$kAuditSettingTo${kt.isEmpty ? '—' : kt}');
  }
  final fields = d['fields'];
  if (fields is List && fields.isNotEmpty) {
    parts.add('$kAuditChangedFields${fields.map((e) => auditFieldName('$e')).join(kCommaSeparator)}');
  }
  final from = d['from_status'] ?? d['previous_status'] ?? d['old_status'] ?? d['old'];
  final to = d['to_status'] ?? d['new_status'] ?? d['status'] ?? d['new'];
  final note = d['note'] ?? d['reason'];
  final f = _statusText(from);
  final t = _statusText(to);
  if (f.isNotEmpty || t.isNotEmpty) {
    // من غير حالة سابقة: «الحالة: ملغي» بدون سهم (الـ«—» كانت بتبان ناقصة).
    parts.add(f.isEmpty
        ? '$kAuditStatusChange$t'
        : '$kAuditStatusChange$f ← ${t.isEmpty ? '—' : t}');
  }
  if (note != null && '$note'.trim().isNotEmpty) parts.add('$kAuditDetailsNote${'$note'.trim()}');
  return parts.join('  •  ');
}

/// اسم المفتاح بلغة بشرية في سجل التغيير. المفتاح التقني بيفضل زي ما هو لو
/// مش معروف، عشان الصف مايختفيش لو المفتاح جديد.
String auditSettingName(String key) => _settingNames[key] ?? key;

const _settingNames = <String, String>{
  'ads.daily_price': kAuditSetAdsDaily,
  'ads.all_daily_price': kAuditSetAdsAll,
  'ads.min_days': kAuditSetAdsMinDays,
  'ads.block_title': kAuditSetAdsBlockTitle,
  'courier_pay_max_km': kAuditSetCourierMaxKm,
  'courier_pay_missing_km': kAuditSetCourierMissingKm,
  'fees.customer_pct': kAuditSetCustomerPct,
  'fees.customer_fixed': kAuditSetCustomerFixed,
  'fees.gateway_pct': kAuditSetGatewayPct,
  'fees.gateway_fixed': kAuditSetGatewayFixed,
  'tax.default_pct': kAuditSetTaxPct,
  'customer_delivery_max_km': kAuditSetDeliveryMaxKm,
  'merchant_debt_cap': kAuditSetDebtCap,
  'subscription_grace_days': kAuditSetGraceDays,
  'courier_enabled': kAuditSetCourierEnabled,
};

/// الفاعل: إيميل الأدمن (actor_email) لو الـAPI رجّعه، وإلا معرّف مختصر (٨ حروف)
/// من actor_id لأدمن، وإلا فاضي (نوع الفاعل بيتعرض لوحده في الصف).
String auditActorShort(Map<String, dynamic> l) {
  final email = '${l['actor_email'] ?? ''}'.trim();
  if (email.isNotEmpty) return email;
  if ('${l['actor_type']}' != 'platform_admin' && l['actor_type'] != null) return '';
  final id = '${l['actor_id'] ?? ''}'.trim();
  if (id.isEmpty) return '';
  return '$kAuditActorIdPrefix${id.length > 8 ? id.substring(0, 8) : id}';
}

/// اسم العمود بلغة بشرية؛ اللي مش معروف بيفضل بالاسم التقني عشان مايختفيش.
String auditFieldName(String col) => _fieldNames[col] ?? col;

const _fieldNames = <String, String>{
  'name': 'الاسم',
  'name_ar': 'الاسم بالعربي',
  'name_en': 'الاسم بالإنجليزي',
  'address': 'العنوان',
  'phone': 'الهاتف',
  'logo_url': 'الشعار',
  'cover_url': 'الغلاف',
  'is_active': 'التفعيل',
  'is_published': 'النشر',
  'is_accepting_orders': 'استقبال الطلبات',
  'accepts_cash': 'الدفع كاش',
  'accepts_card': 'الدفع بالكارت',
  'accepts_wallet': 'الدفع بالمحفظة',
  'min_order': 'الحد الأدنى للطلب',
  'delivery_time_min': 'أقل وقت توصيل',
  'delivery_time_max': 'أقصى وقت توصيل',
  'delivery_base_fee': 'سعر التوصيل الأساسي',
  'delivery_per_km': 'سعر الكيلو',
  'delivery_max_km': 'أقصى مسافة توصيل',
  'delivery_by': 'جهة التوصيل',
  'governorate_id': 'المحافظة',
  'area_id': 'المنطقة',
  'lat': 'خط العرض',
  'lng': 'خط الطول',
  'branch_name': 'اسم الفرع',
  'ads_enabled': 'الإعلانات',
  'ads_daily_price': 'سعر الإعلان اليومي',
  'gateway_fee_pct': 'نسبة رسوم البوابة',
  'gateway_fee_fixed': 'رسوم البوابة الثابتة',
  'billing_type': 'نوع الفوترة',
  'monthly_price': 'السعر الشهري',
  'is_partner': 'متجر شريك',
  'archived_at': 'الأرشفة',
  'description': 'الوصف',
  'image_url': 'الصورة',
  'image_alt': 'وصف الصورة',
  'pricing_mode': 'نوع التسعير',
  'base_price': 'السعر الأساسي',
  'price': 'السعر',
  'is_available': 'التوفر',
  'sort_order': 'الترتيب',
  'category_id': 'القسم',
  'restaurant_id': 'المتجر',
  'parent_id': 'القسم الأب',
  'store_type_id': 'التصنيف الرئيسي',
  'variant_name': 'اسم النوع',
  'menu_item_id': 'الصنف',
  'modifier_group_id': 'مجموعة الإضافات',
  'label_ar': 'الاسم بالعربي',
  'label_en': 'الاسم بالإنجليزي',
  'title': 'العنوان',
  'color': 'اللون',
  'badge_color': 'لون الشارة',
  'badge_text_color': 'لون نص الشارة',
  'code': 'الكود',
  'discount_type': 'نوع الخصم',
  'discount_value': 'قيمة الخصم',
  'max_discount_amount': 'أقصى خصم',
  'min_order_amount': 'أقل قيمة للطلب',
  'fixed_amount': 'مبلغ ثابت',
  'percentage': 'النسبة',
  'funded_by': 'ممول من',
  'starts_at': 'تاريخ البداية',
  'ends_at': 'تاريخ النهاية',
  'expires_at': 'تاريخ الانتهاء',
  'usage_limit': 'حد الاستخدام',
  'usage_count': 'عدد الاستخدام',
  'daily_price': 'السعر اليومي',
  'all_daily_price': 'سعر اليوم لكل التصنيفات',
  'source': 'المصدر',
};

/// صفوف شاشة التفاصيل: كل مفتاح في details بسطر. المعروف بيتعرض بالعربي (المفتاح،
/// من/إلى، الحقول، الحالة، الملاحظة)، والباقي باسم عمود بشري أو التقني لو مجهول،
/// والقيم المركبة بتتعرض JSON كما هي عشان مفيش تفصيلة تتخفى.
List<({String label, String value})> auditDetailRows(Map<String, dynamic> l) {
  final d = l['details'];
  if (d is! Map) return const [];
  final rows = <({String label, String value})>[];
  final used = <String>{};
  String show(Object? v) => v is Map || v is List ? jsonEncode(v) : '${v ?? ''}'.trim();
  final key = '${d['key'] ?? ''}'.trim();
  if (key.isNotEmpty) {
    used.addAll(['key', 'from', 'to']);
    rows.add((label: kAuditSettingChange.trim(), value: auditSettingName(key)));
    rows.add((label: kAuditSettingFrom.trim(), value: show(d['from']).isEmpty ? '—' : show(d['from'])));
    rows.add((label: kAuditSettingTo.trim(), value: show(d['to']).isEmpty ? '—' : show(d['to'])));
  }
  final fields = d['fields'];
  if (fields is List && fields.isNotEmpty) {
    used.add('fields');
    rows.add((label: kAuditChangedFields.trim(), value: fields.map((e) => auditFieldName('$e')).join(kCommaSeparator)));
  }
  for (final k in ['from_status', 'previous_status', 'old_status', 'old']) {
    if (d[k] != null && !used.contains(k)) {
      used.add(k);
      rows.add((label: 'الحالة السابقة', value: _statusText(d[k])));
    }
  }
  for (final k in ['to_status', 'new_status', 'status', 'new']) {
    if (d[k] != null && !used.contains(k)) {
      used.add(k);
      rows.add((label: 'الحالة', value: _statusText(d[k])));
    }
  }
  for (final k in ['note', 'reason']) {
    if (d[k] != null && '${d[k]}'.trim().isNotEmpty && !used.contains(k)) {
      used.add(k);
      rows.add((label: kAuditDetailsNote.trim(), value: '${d[k]}'.trim()));
    }
  }
  d.forEach((k, v) {
    if (used.contains('$k')) return;
    rows.add((label: auditFieldName('$k'), value: show(v)));
  });
  return rows;
}
