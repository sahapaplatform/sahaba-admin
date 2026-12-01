import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';
import '../domain/restaurants_data.dart';

part 'restaurant_form_section.dart';
part 'restaurant_form_ui.dart';
part 'restaurant_form_logic.dart';

class RestaurantForm extends StatefulWidget {
  final Map<String, dynamic>? r;
  final RestaurantsData d;
  const RestaurantForm(this.r, this.d);
  @override
  State<RestaurantForm> createState() => _RestaurantFormState();
}

class _RestaurantFormState extends State<RestaurantForm> {
  late final _name = TextEditingController(text: widget.r?['name'] as String? ?? '');
  late final _slug = TextEditingController(text: widget.r?['slug'] as String? ?? '');
  late final _phone = TextEditingController(text: widget.r?['phone'] as String? ?? '');
  late final _addr = TextEditingController(text: widget.r?['address'] as String? ?? '');
  late final _logo = TextEditingController(text: widget.r?['logo_url'] as String? ?? '');
  late final _cover = TextEditingController(text: widget.r?['cover_url'] as String? ?? '');
  late final _branch = TextEditingController(text: widget.r?['branch_name'] as String? ?? '');
  late final _cuisine = TextEditingController(text: widget.r?['cuisine'] as String? ?? '');
  late final _dtMin = TextEditingController(text: '${widget.r?['delivery_time_min'] ?? ''}');
  late final _dtMax = TextEditingController(text: '${widget.r?['delivery_time_max'] ?? ''}');
  late final _minOrder = TextEditingController(text: '${widget.r?['min_order'] ?? ''}');
  late final _gov = TextEditingController(text: widget.d.placeText(widget.r, 'governorate'));
  late final _area = TextEditingController(text: widget.d.placeText(widget.r, 'area'));
  late final _bAr = TextEditingController(text: widget.r?['badge_text_ar'] as String? ?? '');
  late final _bEn = TextEditingController(text: widget.r?['badge_text_en'] as String? ?? '');
  // color is kept as #RRGGBB here; the opacity slider (0-100) is merged into #RRGGBBAA on save
  late final _bColor = TextEditingController(text: BadgeStyleControls.baseHex(widget.r?['badge_color'] as String?));
  late double _bOpacity = BadgeStyleControls.opacityOf(widget.r?['badge_color'] as String?);
  late final _bFg = TextEditingController(text: widget.r?['badge_text_color'] as String? ?? '');
  late int _bWeight = (widget.r?['badge_font_weight'] as num?)?.toInt() ?? 700;
  // the branch chip on the home card / restaurant page: custom text + style, all optional
  late final _chipAr = TextEditingController(text: widget.r?['branch_chip_text_ar'] as String? ?? '');
  late final _chipEn = TextEditingController(text: widget.r?['branch_chip_text_en'] as String? ?? '');
  late final _chipColor = TextEditingController(text: widget.r?['branch_chip_text_color'] as String? ?? '');
  late final _chipBg = TextEditingController(text: BadgeStyleControls.baseHex(widget.r?['branch_chip_bg_color'] as String?));
  late double _chipBgOpacity = BadgeStyleControls.opacityOf(widget.r?['branch_chip_bg_color'] as String?);
  late int _chipWeight = (widget.r?['branch_chip_font_weight'] as num?)?.toInt() ?? 800;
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
  late bool _bOn;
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
      _bStart = DateTime.tryParse('${r['badge_starts_at'] ?? ''}')?.toLocal();
      _bEnd = DateTime.tryParse('${r['badge_ends_at'] ?? ''}')?.toLocal();
    }
    _loadCats();
  }

  Future<void> _loadCats() async {
    try {
      final types = await Api.i.list('store-types').catchError((_) => <Map<String, dynamic>>[]);
      final cats = await Api.i.list('food-categories');
      var sel = <String>{};
      if (widget.r != null) {
        final links = await Api.i.restaurantCategoryLinks(widget.r!['id'] as String);
        sel = links.map((l) => '${l['category_id']}').toSet();
      }
      if (mounted) {
        setState(() {
          _types = types;
          _storeTypeId ??= widget.r?['store_type_id'] as String? ?? _defaultTypeId();
          _cats = cats;
          _catSel
            ..clear()
            ..addAll(sel);
          _catOrig = sel;
        });
      }
    } catch (_) {}
  }

  /// النوع الافتراضي لمطعم جديد: \"مطاعم\" لو موجود، وإلا أول نوع بالترتيب.
  String? _defaultTypeId() {
    if (_types.isEmpty) return null;
    final rest = _types.where((t) => t['slug'] == 'restaurants');
    return '${(rest.isNotEmpty ? rest.first : _types.first)['id']}';
  }

  /// تصنيفات الأكل التابعة لنوع المتجر المختار بس.
  List<Map<String, dynamic>> get _visCats => _cats
      .where((c) => _storeTypeId == null || '${c['store_type_id'] ?? ''}' == _storeTypeId)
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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
            child: Row(children: [
              Expanded(
                  child: Text(isNew ? 'مطعم جديد' : 'تعديل المطعم',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
              IconButton(
                  onPressed: _busy ? null : () => Navigator.pop(context, false),
                  icon: const Icon(Icons.close),
                  tooltip: 'إغلاق'),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                  'الفورم مقسوم 7 أقسام. الحقول اللي مكتوب عليها (مطلوب) لازم تتملى، والباقي اختياري. الحفظ من زرار "حفظ" تحت.',
                  style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Section('البيانات الأساسية', Icons.storefront_outlined, [
                  _f('اسم المطعم (مطلوب)', _name, 'الاسم اللي بيظهر للعميل فوق المنيو وفي قايمة المطاعم.'),
                  _f('الفرع', _branch,
                      'اختياري. اسم الفرع لو المطعم له أكتر من فرع. بيظهر جنب المنطقة على كارت المطعم وفي عنوان صفحة المطعم. كل فرع بيتضاف كمطعم لوحده، فسيبه فاضي لو مفيش فروع.',
                      hint: 'مثال: فرع سموحة', maxLength: 60),
                  _f('الرابط (slug بالإنجليزي) — مطلوب', _slug,
                      'حروف إنجليزي صغيرة وأرقام وشرطة بس، من غير مسافات. يفضل ما يتغيرش بعد ما يتشارك.',
                      ltr: true, hint: 'مثال: shawarma-sultan'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _slug,
                      builder: (_, v, __) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('رابط المنيو هيبقى:', style: TextStyle(fontSize: 12.5, color: Colors.black54)),
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                                'sahabah.vercel.app/${v.text.trim().isEmpty ? 'slug' : v.text.trim().toLowerCase()}',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  _f('التليفون', _phone, 'اختياري. رقم المطعم اللي بيظهر للعميل للتواصل.',
                      ltr: true, kb: TextInputType.phone),
                  DropdownButtonFormField<String>(
                    initialValue: _types.any((t) => '${t['id']}' == _storeTypeId) ? _storeTypeId : null,
                    decoration: const InputDecoration(labelText: 'نوع المتجر (مطلوب)'),
                    items: [
                      for (final t in _types)
                        DropdownMenuItem(
                            value: '${t['id']}',
                            child: Text(
                                '${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : ' (مقفول)'}')),
                    ],
                    onChanged: _busy
                        ? null
                        : (v) => setState(() {
                              _storeTypeId = v;
                              // شيل من الاختيارات أي تصنيف مش تابع للنوع الجديد
                              final allowed = _visCats.map((c) => '${c['id']}').toSet();
                              _catSel.retainWhere((id) => allowed.contains(id));
                            }),
                  ),
                  _h('النوع اللي المتجر ده تابع له (مطعم، صيدلية، سوبر ماركت...). بيحدد تصنيفات الأكل اللي تقدر تختارها في القسم اللي تحت، ومستقبلاً بيحدد المتجر يظهر جوه كارت أنهي نوع في الرئيسية. الأنواع نفسها بتتظبط من شاشة "أنواع المتاجر" في المنيو الجانبي.'),
                  if ('${widget.r?['store_type'] ?? ''}'.trim().isNotEmpty)
                    _h('ملاحظة قديمة مكتوبة بالنص: "${widget.r?['store_type']}" - مش بتظهر للعميل ومش مستخدمة، النوع الحقيقي هو اللي فوق.'),
                ],
                    step: 1,
                    hint: 'الاسم والرابط والفرع والتليفون: البيانات اللي بتظهر للعميل في كل مكان.'),
                _Section('مكان المطعم', Icons.place_outlined, [
                  _f('المحافظة (مطلوب)', _gov, 'اكتب اسم المحافظة بنفسك.', hint: 'مثال: الإسكندرية', maxLength: 80),
                  _f('المنطقة', _area, 'اختياري. اكتب اسم المنطقة.',
                      hint: 'مثال: سموحة', maxLength: 80),
                  _f('العنوان بالتفصيل', _addr,
                      'اختياري. الشارع والمعلم القريب. بيظهر للعميل في صفحة المطعم.'),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                        'ملحوظة مهمة: ده مكان المطعم نفسه بس. المطعم مش هيظهر للعملاء في الرئيسية إلا بعد ما تضيف له منطقة توصيل واحدة على الأقل من شاشة مناطق التوصيل. وكمان ضيف له أصناف في المنيو.',
                        style: TextStyle(fontSize: 12.5, height: 1.5, color: Color(0xFFB45309), fontWeight: FontWeight.w600)),
                  ),
                ],
                    step: 2,
                    hint: 'عنوان المطعم اللي بيظهر للعميل في صفحة المطعم.'),
                _Section('تصنيفات الأكل (بتظهر للعميل)', Icons.fastfood_outlined, [
                  if (_cats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('لسه مفيش تصنيفات. ضيفها من شاشة "تصنيفات الأكل" في المنيو الجانبي وبعدين ارجع اختار منها هنا.',
                          style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                    )
                  else if (_visCats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('مفيش تصنيفات أكل تابعة لنوع المتجر ده لسه. ضيفها من شاشة "تصنيفات الأكل" واختار لها نفس النوع.',
                          style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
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
                              label: Text('${c['name_ar'] ?? c['name_en'] ?? c['label']}'),
                            ),
                        ],
                      ),
                    ),
                  _f('ملاحظة عن نوع الأكل (داخلية، اختياري)', _cuisine,
                      'ملاحظة ليك بس، مش بتظهر للعميل في أي مكان. اللي العميل بيشوفه على الكارت وفي صفحة المطعم هو تصنيفات الأكل اللي فوق.'),
                ],
                    step: 3,
                    hint: 'اختار هنا تصنيفات الأكل (برجر، بيتزا، حلويات...). نفس التصنيفات بتظهر على الكارت وفي صفحة المطعم، وهي الدواير اللي في الرئيسية وبتفلتر المطاعم لما العميل يضغط عليها. دي حاجة مختلفة عن أقسام المنيو (مشروبات، سندوتشات...) اللي بتتظبط من شاشة المنيو. تصنيفات الأكل هي الدواير اللي بتظهر في الرئيسية عند العميل وبتفلتر المطاعم. مطعم من غير أي تصنيف بيظهر في "عرض الكل" بس. الربط بالـ id، فتغيير اسم التصنيف بعدين مش بيفصل اللينك.'),
                _Section('التوصيل', Icons.delivery_dining_outlined, [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: _f('من (دقيقة)', _dtMin, 'أقل وقت متوقع للتوصيل.',
                            kb: TextInputType.number, ltr: true)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _f('إلى (دقيقة)', _dtMax, 'أكبر وقت متوقع. لازم يكون أكبر من "من".',
                            kb: TextInputType.number, ltr: true)),
                  ]),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text('سيب الاتنين فاضيين لو مش عايز وقت توصيل يظهر للعميل.',
                        style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                  ),
                  _f('أقل مبلغ للطلب (ج.م) - اختياري', _minOrder,
                      'أقل قيمة أصناف يقدر العميل يطلبها من المطعم ده، من غير رسوم الخدمة والتوصيل. بتظهر على كارت المطعم وفي صفحته (زي "أقل طلب 50 ج.م")، والطلب الأقل من كده بيترفض. سيبها فاضية لو مفيش حد أدنى.',
                      kb: TextInputType.number, ltr: true, hint: 'مثال: 50'),
                ],
                    step: 4,
                    hint: 'وقت التوصيل المتوقع والحد الأدنى للطلب اللي بيظهروا على كارت المطعم وفي صفحته. الاتنين اختياريين.'),
                _Section('الصور', Icons.image_outlined, [
                  _label('الشعار (اللوجو)', 'صورة مربعة بتظهر جنب اسم المطعم. بتتضغط تلقائيا.'),
                  ImageField(
                      controller: _logo,
                      restaurantId: widget.r?['id'] as String?,
                      kind: 'logo',
                      pending: _logoPend,
                      label: 'الشعار'),
                  const SizedBox(height: 18),
                  _label('صورة الغلاف', 'صورة عريضة بتظهر فوق صفحة المطعم. بتتضغط تلقائيا.'),
                  ImageField(
                      controller: _cover,
                      restaurantId: widget.r?['id'] as String?,
                      kind: 'cover',
                      pending: _coverPend,
                      label: 'الغلاف'),
                  const SizedBox(height: 10),
                ],
                    step: 5,
                    hint: 'صور المطعم. بتتضغط تلقائيا قبل الرفع.'),
                _Section('الشارة على كارت المطعم', Icons.local_offer_outlined, [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تفعيل الشارة', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('لو مقفولة الشارة ما بتظهرش للعميل خالص، حتى لو جوه الفترة.'),
                    value: _bOn,
                    onChanged: (v) => setState(() => _bOn = v),
                  ),
                  const SizedBox(height: 8),
                  _badgePreview(),
                  _f('نص الشارة بالعربي', _bAr,
                      'بيظهر جنب اسم المطعم. لو سيبته فاضي هتظهر كلمة "جديد". أقصى حاجة 20 حرف.',
                      maxLength: 20, onChanged: (_) => setState(() {}), hint: 'جديد'),
                  _f('Badge text (English)', _bEn,
                      'نفس النص للعميل اللي بيستخدم الموقع بالإنجليزي. لو فاضي بيظهر النص العربي أو "New".',
                      maxLength: 20, ltr: true),
                  BadgeStyleControls(
                    bgColor: _bColor,
                    bgOpacity: _bOpacity,
                    onBgOpacity: (v) => setState(() => _bOpacity = v),
                    textColor: _bFg,
                    fontWeight: _bWeight,
                    onFontWeight: (v) => setState(() => _bWeight = v),
                    defaultBgHex: _defaultBadgeHex,
                    defaultFgHex: _badgeAutoFg(),
                    previewText: _bAr.text.trim().isEmpty ? 'جديد' : _bAr.text.trim(),
                    bgPresets: const ['#E4570F', '#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#212121'],
                    onChanged: () => setState(() {}),
                  ),
                  _dt('بداية الشارة', _bStart,
                      'من إمتى تبدأ تظهر للعميل (تاريخ ووقت). سيبها فاضية لو عايزها تظهر من دلوقتي.',
                      (v) => _bStart = v),
                  _dt('نهاية الشارة', _bEnd,
                      'إمتى تختفي (تاريخ ووقت). سيبها فاضية لو مش عايزها تنتهي لوحدها.', (v) => _bEnd = v),
                ],
                    step: 6,
                    hint: 'شارة صغيرة بتظهر جنب اسم المطعم على كارت المطعم في الرئيسية (زي "جديد" أو "خصم"). اختيارية.'),
                _Section('إعلان على كارت المطعم', Icons.campaign_outlined, [
                  BadgeStyleControls(
                    textAr: _chipAr,
                    textArLabel: 'نص الإعلان بالعربي',
                    textArHelp: 'خانة حرة بتظهر زي ما كتبتها بالظبط على كارت المطعم. مش مربوطة بالفرع، ولو سبتها فاضية مش هتظهر خالص.',
                    textArHint: 'مثال: pro',
                    textEn: _chipEn,
                    textEnLabel: 'Ad text (English)',
                    textEnHelp: 'نفس الإعلان للعميل اللي بيستخدم الموقع بالإنجليزي. لو فاضي بيظهر النص العربي.',
                    previewText: _chipAr.text.trim(),
                    bgColor: _chipBg,
                    bgOpacity: _chipBgOpacity,
                    onBgOpacity: (v) => setState(() => _chipBgOpacity = v),
                    textColor: _chipColor,
                    fontWeight: _chipWeight,
                    onFontWeight: (v) => setState(() => _chipWeight = v),
                    defaultBgHex: _defaultChipBgHex,
                    defaultFgHex: _defaultChipFgHex,
                    onChanged: () => setState(() {}),
                  ),
                ],
                    step: 7,
                    hint: 'إعلان حر على كارت المطعم في الرئيسية وفي صفحة المطعم، زي pro أو عرض. مش مربوط بالفرع ومش بيغيّر اسمه. سيبه فاضي لو مش عايز إعلان.'),
              ]),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(children: [
              Expanded(
                  child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: _busy ? null : _save,
                      child: Text(_busy ? 'جاري الحفظ...' : 'حفظ'))),
              const SizedBox(width: 12),
              TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
                  onPressed: _busy ? null : () => Navigator.pop(context, false),
                  child: const Text('إلغاء')),
            ]),
          ),
        ]),
      ),
    );
  }
}

