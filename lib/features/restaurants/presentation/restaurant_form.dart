import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';
import '../domain/restaurants_data.dart';

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  final List<Widget> children;
  const _Section(this.title, this.icon, this.children, {this.hint, this.step});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7E1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (step != null) ...[
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
              child: Text('$step',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            const SizedBox(width: 8),
          ],
          Icon(icon, size: 20, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        ]),
        if (hint != null)
          Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(hint!, style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.grey.shade700))),
        const SizedBox(height: 14),
        ...children,
      ]),
    );
  }
}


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
  late final _storeType = TextEditingController(text: widget.r?['store_type'] as String? ?? '');
  late final _cuisine = TextEditingController(text: widget.r?['cuisine'] as String? ?? '');
  late final _dtMin = TextEditingController(text: '${widget.r?['delivery_time_min'] ?? ''}');
  late final _dtMax = TextEditingController(text: '${widget.r?['delivery_time_max'] ?? ''}');
  late final _gov = TextEditingController(text: widget.d.placeText(widget.r, 'governorate'));
  late final _dist = TextEditingController(text: widget.d.placeText(widget.r, 'district'));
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
  String _badgeAutoFg() {
    final hex = _bColor.text.trim();
    final ok = RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex);
    final base = Color(int.parse('FF${(ok ? hex : _defaultBadgeHex).substring(1)}', radix: 16));
    final al = _bOpacity / 100;
    double mix(double c) => c * 255 * al + 255 * (1 - al);
    final lum = (mix(base.r) * 299 + mix(base.g) * 587 + mix(base.b) * 114) / 1000;
    return lum > 160 ? '#222222' : '#FFFFFF';
  }
  final _logoPend = PendingImage();
  final _coverPend = PendingImage();
  bool _busy = false;
  List<Map<String, dynamic>> _cats = [];
  final Set<String> _catSel = {};
  Set<String> _catOrig = {};
  late bool _bOn;
  DateTime? _bStart;
  DateTime? _bEnd;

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
      final cats = await Api.i.list('food-categories');
      var sel = <String>{};
      if (widget.r != null) {
        final links = await Api.i.restaurantCategoryLinks(widget.r!['id'] as String);
        sel = links.map((l) => '${l['category_id']}').toSet();
      }
      if (mounted) {
        setState(() {
          _cats = cats;
          _catSel
            ..clear()
            ..addAll(sel);
          _catOrig = sel;
        });
      }
    } catch (_) {}
  }

  String _fmt(DateTime? t) {
    if (t == null) return '';
    String p(int n) => n.toString().padLeft(2, '0');
    return '${t.year}/${p(t.month)}/${p(t.day)}  ${p(t.hour)}:${p(t.minute)}';
  }

  Future<DateTime?> _pickDT(DateTime? cur) async {
    final base = cur ?? DateTime.now();
    final day = await showDatePicker(
        context: context,
        initialDate: base,
        firstDate: DateTime(2024),
        lastDate: DateTime(2100));
    if (day == null || !mounted) return null;
    final tm = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base));
    if (tm == null) return null;
    return DateTime(day.year, day.month, day.day, tm.hour, tm.minute);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _slug.text.trim().isEmpty) {
      toast(context, 'الاسم والرابط (slug) مطلوبين', error: true);
      return;
    }
    if (!RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(_slug.text.trim().toLowerCase()) ||
        _slug.text.trim().length < 2) {
      toast(context, 'الرابط: حروف إنجليزي وأرقام وشرطة بس، من غير مسافات', error: true);
      return;
    }
    if (_gov.text.trim().isEmpty) {
      toast(context, 'اكتب المحافظة', error: true);
      return;
    }
    if (_dist.text.trim().isEmpty && _area.text.trim().isNotEmpty) {
      toast(context, 'اكتب الحي قبل المنطقة', error: true);
      return;
    }
    final tMin = int.tryParse(_dtMin.text.trim());
    final tMax = int.tryParse(_dtMax.text.trim());
    if ((_dtMin.text.trim().isNotEmpty && tMin == null) || (_dtMax.text.trim().isNotEmpty && tMax == null) || (tMin == null) != (tMax == null)) {
      toast(context, 'وقت التوصيل: اكتب من وإلى بالدقايق (أرقام) أو سيبهم فاضيين', error: true);
      return;
    }
    if (tMin != null && tMax != null && tMax < tMin) {
      toast(context, 'وقت التوصيل: الحد الأقصى لازم يكون أكبر من الأدنى', error: true);
      return;
    }
    if (_bStart != null && _bEnd != null && !_bEnd!.isAfter(_bStart!)) {
      toast(context, 'الشارة: وقت النهاية لازم يكون بعد وقت البداية', error: true);
      return;
    }
    final bcErr = BadgeStyleControls.colorError(_bColor.text, 'لون الشارة');
    if (bcErr != null) {
      toast(context, bcErr, error: true);
      return;
    }
    final bFgErr = BadgeStyleControls.colorError(_bFg.text, 'لون نص الشارة');
    if (bFgErr != null) {
      toast(context, bFgErr, error: true);
      return;
    }
    final chipFgErr = BadgeStyleControls.colorError(_chipColor.text, 'لون نص الإعلان');
    if (chipFgErr != null) {
      toast(context, chipFgErr, error: true);
      return;
    }
    final chipBgErr = BadgeStyleControls.colorError(_chipBg.text, 'لون خلفية الإعلان');
    if (chipBgErr != null) {
      toast(context, chipBgErr, error: true);
      return;
    }
    final chipFg = BadgeStyleControls.finalFg(_chipColor.text);
    final finalChipBg = BadgeStyleControls.finalBg(_chipBg.text, _chipBgOpacity, _defaultChipBgHex);
    final finalColor = BadgeStyleControls.finalBg(_bColor.text, _bOpacity, _defaultBadgeHex);
    final finalBadgeFg = BadgeStyleControls.finalFg(_bFg.text)?.toUpperCase();
    String? nz(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final body = {
      'badge_enabled': _bOn,
      'badge_starts_at': _bStart?.toUtc().toIso8601String(),
      'badge_ends_at': _bEnd?.toUtc().toIso8601String(),
      'badge_text_ar': nz(_bAr),
      'badge_text_en': nz(_bEn),
      'badge_color': finalColor,
      'badge_text_color': finalBadgeFg,
      'badge_font_weight': _bWeight,
      'branch_name': nz(_branch),
      'branch_chip_text_ar': nz(_chipAr),
      'branch_chip_text_en': nz(_chipEn),
      'branch_chip_font_weight': _chipWeight,
      'branch_chip_text_color': chipFg,
      'branch_chip_bg_color': finalChipBg,
      'store_type': nz(_storeType),
      'cuisine': nz(_cuisine),
      'delivery_time_min': tMin,
      'delivery_time_max': tMax,
      'name': _name.text.trim(),
      'slug': _slug.text.trim().toLowerCase(),
      'phone': nz(_phone),
      'address': nz(_addr),
      'logo_url': nz(_logo),
      'governorate_text': nz(_gov),
      'district_text': nz(_dist),
      'area_text': nz(_area),
      'governorate_id': null,
      'district_id': null,
      'area_id': null,
      'cover_url': nz(_cover),
    };
    setState(() => _busy = true);
    try {
      if (widget.r == null) {
        final created = await Api.i.create('restaurants', body);
        final id = created['id'] as String;
        final up = <String, dynamic>{};
        try {
          if (_logoPend.image != null) {
            up['logo_url'] = await Api.i.uploadImage(id, 'logo', _logoPend.image!.ext, _logoPend.image!.bytes);
          }
          if (_coverPend.image != null) {
            up['cover_url'] = await Api.i.uploadImage(id, 'cover', _coverPend.image!.ext, _coverPend.image!.bytes);
          }
          if (up.isNotEmpty) await Api.i.update('restaurants', id, up);
        } catch (e) {
          if (mounted) toast(context, 'المطعم اتضاف بس رفع الصورة فشل. افتح تعديل وارفعها تاني', error: true);
        }
        await _syncCats(id);
      } else {
        await Api.i.update('restaurants', widget.r!['id'] as String, body);
        await _syncCats(widget.r!['id'] as String);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _syncCats(String rid) async {
    try {
      for (final cid in _catSel.difference(_catOrig)) {
        await Api.i.linkCategory(rid, cid);
      }
      for (final cid in _catOrig.difference(_catSel)) {
        await Api.i.unlinkCategory(rid, cid);
      }
      _catOrig = Set.of(_catSel);
      Api.i.clearCache();
    } catch (e) {
      if (mounted) toast(context, 'اتحفظ المطعم بس ربط تصنيفات الأكل فشل. افتح تعديل وجرّب تاني', error: true);
    }
  }

  // one field: label on the border, the explanation right under it
  Widget _f(String l, TextEditingController c, String help,
      {bool ltr = false, TextInputType? kb, int? maxLength, String? hint, ValueChanged<String>? onChanged}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: TextField(
          controller: c,
          keyboardType: kb,
          maxLength: maxLength,
          onChanged: onChanged,
          textDirection: ltr ? TextDirection.ltr : null,
          decoration: InputDecoration(
              labelText: l,
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400),
              helperText: help,
              helperMaxLines: 5,
              counterText: '',
              filled: true,
              fillColor: Colors.white,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: const OutlineInputBorder()),
        ),
      );

  Widget _dt(String l, DateTime? v, String help, ValueChanged<DateTime?> set) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: TextField(
          readOnly: true,
          controller: TextEditingController(text: _fmt(v)),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          onTap: () async {
            final n = await _pickDT(v);
            if (n != null) setState(() => set(n));
          },
          decoration: InputDecoration(
              labelText: l,
              hintText: 'اضغط عشان تختار',
              helperText: help,
              helperMaxLines: 5,
              filled: true,
              fillColor: Colors.white,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixIcon: v == null
                  ? const Icon(Icons.event_outlined)
                  : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'مسح',
                      onPressed: () => setState(() => set(null))),
              border: const OutlineInputBorder()),
        ),
      );

  Widget _label(String t, String help) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 2),
          Text(help, style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.grey.shade700)),
        ]),
      );

  Widget _badgePreview() {
    final now = DateTime.now();
    String st;
    Color sc;
    if (!_bOn) {
      st = 'الشارة متوقفة، مش هتظهر للعميل';
      sc = Colors.grey.shade700;
    } else if (_bStart != null && _bStart!.isAfter(now)) {
      st = 'لسه ما بدأتش، هتظهر ${_fmt(_bStart)}';
      sc = Colors.orange.shade800;
    } else if (_bEnd != null && !_bEnd!.isAfter(now)) {
      st = 'انتهت، مش بتظهر للعميل دلوقتي';
      sc = Colors.red.shade800;
    } else {
      st = _bEnd == null ? 'شغالة دلوقتي ومن غير نهاية' : 'شغالة دلوقتي وتنتهي ${_fmt(_bEnd)}';
      sc = Colors.green.shade800;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Expanded(child: Text(st, style: TextStyle(fontSize: 13, height: 1.5, color: sc, fontWeight: FontWeight.w600))),
      ]),
    );
  }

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
                  _f('نوع المتجر (اختياري - مؤجلة)', _storeType,
                      'اختياري، ولسه مؤجلة: الخانة دي داخلية في الأدمن ومش بتظهر للعميل في أي مكان دلوقتي، لا على كارت المطعم ولا في صفحة المطعم. اللي العميل بيشوفه هو تصنيفات الأكل في القسم اللي تحت. هنستخدم نوع المتجر لما نضيف ماركت وصيدلية، وساعتها لكل نوع هيبقى كارت لوحده في الرئيسية. سيبها فاضية عادي.',
                      maxLength: 40, hint: 'مثال: مطعم'),
                ],
                    step: 1,
                    hint: 'الاسم والرابط والفرع والتليفون: البيانات اللي بتظهر للعميل في كل مكان.'),
                _Section('مكان المطعم', Icons.place_outlined, [
                  _f('المحافظة (مطلوب)', _gov, 'اكتب اسم المحافظة بنفسك.', hint: 'مثال: الإسكندرية', maxLength: 80),
                  _f('الحي', _dist, 'اختياري. اكتب اسم الحي.', hint: 'مثال: سموحة', maxLength: 80),
                  _f('المنطقة', _area, 'اختياري. اسم المنطقة جوه الحي، ومحتاجة الحي الأول.',
                      hint: 'مثال: شارع التجربة', maxLength: 80),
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
                _Section('التصنيفات والوصف', Icons.fastfood_outlined, [
                  if (_cats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('لسه مفيش تصنيفات. ضيفها من شاشة "تصنيفات الأكل" في المنيو الجانبي وبعدين ارجع اختار منها هنا.',
                          style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in _cats)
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
                  _f('سطر الكوزين على صفحة المنيو', _cuisine,
                      'اختياري. بيظهر في راس صفحة المنيو جوه المطعم بس، ومش بيظهر على كارت المطعم. مثال: عربي، مشويات.'),
                ],
                    step: 3,
                    hint: 'تصنيفات الأكل هي الدواير اللي بتظهر في الرئيسية عند العميل وبتفلتر المطاعم. مطعم من غير أي تصنيف بيظهر في "عرض الكل" بس. الربط بالـ id، فتغيير اسم التصنيف بعدين مش بيفصل اللينك.'),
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
                ],
                    step: 4,
                    hint: 'وقت التوصيل المتوقع اللي بيظهر على كارت المطعم وفي صفحته. اختياري.'),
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
                    previewText: _chipAr.text.trim().isNotEmpty ? _chipAr.text.trim() : 'pro',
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

