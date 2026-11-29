import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';
import '../domain/restaurants_data.dart';

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final List<Widget> children;
  const _Section(this.title, this.icon, this.children, {this.hint});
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
  late final _bColor = TextEditingController(text: _baseHex(widget.r?['badge_color'] as String?));
  late double _bOpacity = _opacityOf(widget.r?['badge_color'] as String?);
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
  static String _baseHex(String? v) => (v != null && v.length >= 7) ? v.substring(0, 7) : (v ?? '');
  static double _opacityOf(String? v) {
    if (v == null || v.length != 9) return 100;
    final a = int.tryParse(v.substring(7, 9), radix: 16);
    return a == null ? 100 : (a / 255 * 100).roundToDouble();
  }
  final _logoPend = PendingImage();
  final _coverPend = PendingImage();
  bool _busy = false;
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
    final bc = _bColor.text.trim();
    if (bc.isNotEmpty && !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(bc)) {
      toast(context, 'لون الشارة: اكتب كود زي #E53935 أو اختار من الألوان', error: true);
      return;
    }
    final chipFgErr = BadgeStyleControls.colorError(_chipColor.text, 'لون نص خانة الفرع');
    if (chipFgErr != null) {
      toast(context, chipFgErr, error: true);
      return;
    }
    final chipBgErr = BadgeStyleControls.colorError(_chipBg.text, 'لون خلفية خانة الفرع');
    if (chipBgErr != null) {
      toast(context, chipBgErr, error: true);
      return;
    }
    final chipFg = BadgeStyleControls.finalFg(_chipColor.text);
    final finalChipBg = BadgeStyleControls.finalBg(_chipBg.text, _chipBgOpacity, _defaultChipBgHex);
    final alphaHex = (_bOpacity / 100 * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    String? finalColor;
    if (_bOpacity < 100) {
      finalColor = (bc.isEmpty ? _defaultBadgeHex : bc.toUpperCase()) + alphaHex;
    } else {
      finalColor = bc.isEmpty ? null : bc;
    }
    String? nz(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final body = {
      'badge_enabled': _bOn,
      'badge_starts_at': _bStart?.toUtc().toIso8601String(),
      'badge_ends_at': _bEnd?.toUtc().toIso8601String(),
      'badge_text_ar': nz(_bAr),
      'badge_text_en': nz(_bEn),
      'badge_color': finalColor,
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
      } else {
        await Api.i.update('restaurants', widget.r!['id'] as String, body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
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
              helperMaxLines: 3,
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
              helperMaxLines: 3,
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
    final hex = _bColor.text.trim();
    final ok = RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex);
    final base = Color(int.parse('FF${(ok ? hex : _defaultBadgeHex).substring(1)}', radix: 16));
    final bg = base.withValues(alpha: _bOpacity / 100);
    // text color from the background as it looks over white (blended by alpha); the text itself is never transparent
    final al = _bOpacity / 100;
    double mix(double c) => c * 255 * al + 255 * (1 - al);
    final lum = (mix(base.r) * 299 + mix(base.g) * 587 + mix(base.b) * 114) / 1000;
    final fg = lum > 160 ? const Color(0xFF222222) : Colors.white;
    final txt = _bAr.text.trim().isEmpty ? 'جديد' : _bAr.text.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
          child: Text(txt, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
        const SizedBox(width: 10),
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
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Section('البيانات الأساسية', Icons.storefront_outlined, [
                  _f('اسم المطعم', _name, 'الاسم اللي بيظهر للعميل فوق المنيو وفي قايمة المطاعم.'),
                  _f('الفرع', _branch,
                      'اختياري. اسم الفرع لو المطعم له أكتر من فرع، بيظهر تحت الشعار في صفحة المطعم. كل فرع بيتضاف كمطعم لوحده. سيبه فاضي لو مفيش فروع.',
                      hint: 'مثال: فرع سموحة', maxLength: 60),
                  _f('الرابط (slug بالإنجليزي)', _slug,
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
                  _f('التليفون', _phone, 'رقم المطعم اللي بيظهر للعميل للتواصل. اختياري.',
                      ltr: true, kb: TextInputType.phone),
                  _f('نوع المتجر', _storeType,
                      'بيحدد التبويب اللي المطعم بيظهر تحته عند العميل. مثال: مطعم، كافيه، سوبر ماركت.',
                      maxLength: 40),
                  _f('التصنيف', _cuisine,
                      'افصل بين التصنيفات بفاصلة أو نقطة أو شرطة أو /. بيظهروا على كارت المطعم وبيستخدمهم العميل في الفلترة. مثال: عربي، مشويات.'),
                ]),
                _Section('مكان المطعم', Icons.place_outlined, [
                  _f('المحافظة', _gov, 'اكتب اسم المحافظة بنفسك. مطلوبة.', hint: 'مثال: الإسكندرية', maxLength: 80),
                  _f('الحي', _dist, 'اكتب اسم الحي. اختياري.', hint: 'مثال: سموحة', maxLength: 80),
                  _f('المنطقة', _area, 'اكتب اسم المنطقة جوه الحي. اختياري. محتاجة الحي الأول.',
                      hint: 'مثال: شارع التجربة', maxLength: 80),
                  _f('العنوان بالتفصيل', _addr,
                      'الشارع والمعلم القريب. بيظهر للعميل في صفحة المطعم. اختياري.'),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                        'ملحوظة مهمة: ده مكان المطعم نفسه بس. المطعم مش هيظهر للعملاء في الرئيسية إلا بعد ما تضيف له منطقة توصيل واحدة على الأقل من شاشة مناطق التوصيل. وكمان ضيف له أصناف في المنيو.',
                        style: TextStyle(fontSize: 12.5, height: 1.5, color: Color(0xFFB45309), fontWeight: FontWeight.w600)),
                  ),
                ]),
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
                ]),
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
                  _label('لون الشارة', 'اختار لون جاهز أو اكتب الكود بنفسك. لو سيبته فاضي بيتحط اللون الافتراضي.'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      for (final c in const ['#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#6D4C41', '#212121'])
                        InkWell(
                          onTap: () => setState(() => _bColor.text = c),
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                                color: Color(int.parse('FF${c.substring(1)}', radix: 16)),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: _bColor.text.toUpperCase() == c ? Colors.black : Colors.black12,
                                    width: _bColor.text.toUpperCase() == c ? 3 : 1)),
                          ),
                        ),
                      SizedBox(
                          width: 150,
                          child: TextField(
                              controller: _bColor,
                              onChanged: (_) => setState(() {}),
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(
                                  labelText: 'الكود', hintText: '#RRGGBB', filled: true, fillColor: Colors.white))),
                      TextButton(onPressed: () => setState(() => _bColor.text = ''), child: const Text('الافتراضي')),
                    ]),
                  ),
                  _label('شفافية اللون', 'حرّك الشريط: 100% لون كامل، وكل ما تقلل الرقم اللون بيبقى أشفاف. لو سيبت اللون الافتراضي بتتطبق الشفافية عليه.'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Row(children: [
                      Expanded(
                        child: Slider(
                          value: _bOpacity,
                          min: 0,
                          max: 100,
                          divisions: 20,
                          label: '${_bOpacity.round()}%',
                          onChanged: (v) => setState(() => _bOpacity = v),
                        ),
                      ),
                      SizedBox(
                          width: 52,
                          child: Text('${_bOpacity.round()}%',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w700))),
                    ]),
                  ),
                  _dt('بداية الشارة', _bStart,
                      'من إمتى تبدأ تظهر للعميل (تاريخ ووقت). سيبها فاضية لو عايزها تظهر من دلوقتي.',
                      (v) => _bStart = v),
                  _dt('نهاية الشارة', _bEnd,
                      'إمتى تختفي (تاريخ ووقت). سيبها فاضية لو مش عايزها تنتهي لوحدها.', (v) => _bEnd = v),
                ]),
                _Section('خانة الفرع على كارت المطعم', Icons.label_outline, [
                  BadgeStyleControls(
                    textAr: _chipAr,
                    textArLabel: 'نص الخانة بالعربي',
                    textArHelp: 'الخانة الرمادي على كارت المطعم. اكتب فيها أي نص بدل اسم الفرع. لو سيبته فاضي بيظهر اسم الفرع زي ما هو.',
                    textArHint: 'مثال: الفرع الرئيسي',
                    textEn: _chipEn,
                    textEnLabel: 'Chip text (English)',
                    textEnHelp: 'نفس الخانة للعميل اللي بيستخدم الموقع بالإنجليزي. لو فاضي بيظهر النص العربي أو اسم الفرع.',
                    previewText: _chipAr.text.trim().isNotEmpty
                        ? _chipAr.text.trim()
                        : (_branch.text.trim().isNotEmpty ? _branch.text.trim() : 'اسم الفرع'),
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
                ], hint: 'الخانة اللي مكتوب فيها اسم الفرع على كارت المطعم في الرئيسية. كل اللي تحت اختياري، وسيبه فاضي لو عايز الشكل الحالي.'),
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
                ]),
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

