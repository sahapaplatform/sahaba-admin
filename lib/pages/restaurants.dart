import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../common.dart';
import '../forms.dart';

class RestaurantsPage extends StatefulWidget {
  const RestaurantsPage({super.key});
  @override
  State<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _Data {
  final List<Map<String, dynamic>> restaurants, subs, plans, governorates, districts, areas;
  _Data(this.restaurants, this.subs, this.plans, this.governorates, this.districts, this.areas);
  String place(Map<String, dynamic> r) {
    final g = governorates.where((x) => x['id'] == r['governorate_id']);
    final d = districts.where((x) => x['id'] == r['district_id']);
    final a = areas.where((x) => x['id'] == r['area_id']);
    return [
      if (g.isNotEmpty) g.first['name_ar'],
      if (d.isNotEmpty) d.first['name_ar'],
      if (a.isNotEmpty) a.first['name_ar'],
    ].join(' · ');
  }
  Map<String, dynamic>? subOf(String rid) {
    Map<String, dynamic>? best;
    for (final s in subs) {
      if (s['restaurant_id'] != rid) continue;
      if (best == null ||
          (DateTime.tryParse('${s['ends_at']}') ?? DateTime(2000))
              .isAfter(DateTime.tryParse('${best['ends_at']}') ?? DateTime(2000))) {
        best = s;
      }
    }
    return best;
  }
}

class _RestaurantsPageState extends State<RestaurantsPage> {
  Future<_Data>? _f;
  _Data? _cache;
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = () async {
        final g = await Api.i.get('governorates');
        final r = await Future.wait([
          Api.i.list('restaurants'),
          Api.i.list('subscriptions'),
          Api.i.list('plans'),
          Api.i.list('districts'),
          Api.i.list('areas'),
        ]);
        final data = _Data(r[0], r[1], r[2],
            ((g as Map)['governorates'] as List).cast<Map<String, dynamic>>(), r[3], r[4]);
        _cache = data;
        return data;
      }();
    });
  }

  Future<void> _toggle(Map<String, dynamic> r, String field, bool v) async {
    try {
      await Api.i.update('restaurants', r['id'] as String, {field: v});
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _edit(Map<String, dynamic>? r) async {
    final d = _cache;
    if (d == null) return;
    final ok = await showDialog<bool>(context: context, builder: (_) => _RestaurantForm(r, d));
    if (ok == true) _load();
  }

  Future<void> _hours(Map<String, dynamic> r) async {
    List<Map<String, dynamic>> hours;
    try {
      hours = await Api.i.getHours(r['id'] as String);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return;
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(context: context, builder: (_) => _HoursForm(r, hours));
    if (ok == true) _load();
  }

  Future<void> _archive(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'أرشفة "${r['name']}"؟ هيتشال من الموقع ومن اختيارات العملاء، وبياناته وطلباته بتفضل محفوظة وتقدر ترجعه في أي وقت.',
        ok: 'أرشفة');
    if (!yes) return;
    try {
      await Api.i.post('restaurants/${r['id']}/archive', {});
      if (mounted) toast(context, 'اتأرشف');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _restore(Map<String, dynamic> r) async {
    final yes = await confirmDialog(context, 'استرجاع "${r['name']}"؟ هيرجع يظهر للعملاء تاني.', ok: 'استرجاع');
    if (!yes) return;
    try {
      await Api.i.post('restaurants/${r['id']}/restore', {});
      if (mounted) toast(context, 'اتسترجع');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _hardDelete(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'حذف "${r['name']}" نهائي؟ الحذف النهائي للمطاعم اللي لسه مفيش عليها طلبات أو اشتراكات بس. '
        'لو عليها أي سجل مالي، الأرشفة هي الطريقة الآمنة.',
        ok: 'حذف نهائي');
    if (!yes) return;
    try {
      await Api.i.remove('restaurants', r['id'] as String);
      if (mounted) toast(context, 'اتحذف');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _sub(_Data d, Map<String, dynamic> r) async {
    final ok = await showDialog<bool>(
        context: context, builder: (_) => _SubForm(d.plans, r, d.subOf(r['id'] as String)));
    if (ok == true) _load();
  }

  Future<void> _rotate(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context, 'هيتولد كود جديد لتطبيق "${r['name']}" والكود القديم هيبطل ويتفصل التطبيق المربوط. تكمل؟');
    if (!yes) return;
    try {
      final code = await Api.i.rotateCode(r['id'] as String);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('كود تفعيل ${r['name']}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            SelectableText(code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            const Text('الكود بيظهر مرة واحدة بس. انسخه وابعته لصاحب المطعم.',
                style: TextStyle(color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: () => copyText(c, code), child: const Text('نسخ')),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text('تم')),
          ],
        ),
      );
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('المطاعم', actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text('مطعم جديد')),
      ]),
      Expanded(
        child: Loader<_Data>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final rows = d.restaurants
                .where((r) => _showArchived ? r['archived_at'] != null : r['archived_at'] == null)
                .toList();
            final archivedCount = d.restaurants.where((r) => r['archived_at'] != null).length;
            final chip = Row(mainAxisSize: MainAxisSize.min, children: [
              FilterChip(
                label: Text('المحذوفة ($archivedCount)'),
                selected: _showArchived,
                onSelected: (v) => setState(() => _showArchived = v),
              ),
            ]);
            if (rows.isEmpty) {
              return ListView(padding: pagePad(context), children: [
                chip,
                const SizedBox(height: 12),
                emptyState(_showArchived ? 'مفيش مطاعم محذوفة' : 'مفيش مطاعم'),
              ]);
            }
            return ListView.separated(
              padding: pagePad(context),
              itemCount: rows.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (c, i) {
                if (i == 0) return chip;
                final r = rows[i - 1];
                final s = d.subOf(r['id'] as String);
                final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
                final expired = end == null || end.isBefore(DateTime.now());
                final active = r['is_active'] == true;
                final published = r['is_published'] == true;
                final accepting = r['is_accepting_orders'] == true;
                final archived = r['archived_at'] != null;
                final MaterialColor statusColor = archived || !active
                    ? Colors.red
                    : !published
                        ? Colors.orange
                        : !accepting
                            ? Colors.amber
                            : Colors.green;
                final statusText = archived
                    ? 'محذوف (مؤرشف)'
                    : !active
                    ? 'متوقف'
                    : !published
                        ? 'مش ظاهر للعملاء'
                        : !accepting
                            ? 'مقفول للطلبات'
                            : 'شغال';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${r['name']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            Text('/${r['slug']}  •  ${r['phone'] ?? ''}',
                                style: const TextStyle(color: Colors.grey), textDirection: TextDirection.ltr),
                            if (d.place(r).isNotEmpty)
                              Text('📍 ${d.place(r)}', style: const TextStyle(color: Colors.grey)),
                            if ('${r['address'] ?? ''}'.isNotEmpty)
                              Text('${r['address']}', style: const TextStyle(color: Colors.grey)),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: isNarrow(context) ? 120 : 300),
                          child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text(statusText,
                                style: TextStyle(
                                    color: statusColor.shade800, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 2),
                            Text(
                              _custStatus(r),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                  color: r['customer_open'] == true ? Colors.green.shade800 : Colors.red.shade800,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s == null
                                  ? 'مفيش اشتراك'
                                  : '${s['plan_name_snapshot']}  •  ${expired ? 'انتهى' : 'ينتهي'} ${dOnly(s['ends_at'])}',
                              style: TextStyle(
                                  color: expired ? Colors.red.shade800 : Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11),
                            ),
                          ]),
                        )),
                      ]),
                      const SizedBox(height: 8),
                      Wrap(spacing: 18, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        _sw('شغال', r['is_active'] == true, (v) => _toggle(r, 'is_active', v)),
                        _sw('ظاهر للعملاء', r['is_published'] == true, (v) => _toggle(r, 'is_published', v)),
                        _sw('بيستقبل طلبات', r['is_accepting_orders'] == true,
                            (v) => _toggle(r, 'is_accepting_orders', v)),
                      ]),
                      const SizedBox(height: 4),
                      Wrap(spacing: 18, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        const Text('طرق الدفع:', style: TextStyle(fontWeight: FontWeight.w600)),
                        _sw('كاش عند الاستلام', r['accepts_cash'] != false, (v) => _toggle(r, 'accepts_cash', v)),
                        _sw('فيزا', r['accepts_card'] != false, (v) => _toggle(r, 'accepts_card', v)),
                        _sw('محفظة', r['accepts_wallet'] != false, (v) => _toggle(r, 'accepts_wallet', v)),
                      ]),
                      const Divider(),
                      Wrap(spacing: 8, runSpacing: 6, children: [
                        OutlinedButton.icon(
                            onPressed: () => _edit(r), icon: const Icon(Icons.edit, size: 16), label: const Text('تعديل')),
                        OutlinedButton.icon(
                            onPressed: () => _hours(r),
                            icon: const Icon(Icons.schedule, size: 16),
                            label: const Text('ساعات العمل')),
                        OutlinedButton.icon(
                            onPressed: () => _sub(d, r),
                            icon: const Icon(Icons.workspace_premium, size: 16),
                            label: const Text('الاشتراك')),
                        OutlinedButton.icon(
                            onPressed: () => _rotate(r),
                            icon: const Icon(Icons.key, size: 16),
                            label: const Text('كود تطبيق المطعم')),
                        OutlinedButton.icon(
                            onPressed: () => copyText(context, 'https://menue-web.vercel.app/${r['slug']}'),
                            icon: const Icon(Icons.link, size: 16),
                            label: const Text('نسخ رابط المنيو')),
                        if (archived)
                          OutlinedButton.icon(
                              onPressed: () => _restore(r),
                              icon: const Icon(Icons.restore, size: 16),
                              label: const Text('استرجاع'))
                        else ...[
                          OutlinedButton.icon(
                              onPressed: () => _archive(r),
                              icon: const Icon(Icons.archive_outlined, size: 16),
                              label: const Text('أرشفة')),
                          OutlinedButton.icon(
                              onPressed: () => _hardDelete(r),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('حذف نهائي')),
                        ],
                      ]),
                    ]),
                  ),
                );
              },
            );
          },
        ),
      ),
    ]);
  }

  String _custStatus(Map<String, dynamic> r) {
    if (r['customer_open'] == true) return 'عند العميل: مفتوح';
    const names = {
      'archived': 'مؤرشف',
      'inactive': 'متوقف',
      'unpublished': 'مش ظاهر',
      'not_accepting': 'مش بيستقبل طلبات',
      'no_subscription': 'الاشتراك منتهي',
      'outside_hours': 'برة ساعات العمل',
    };
    final rs = ((r['closed_reasons'] as List?) ?? const []).map((x) => names['$x'] ?? '$x').toList();
    final h = r['hours_today'];
    final hs = h != null && '$h'.isNotEmpty && rs.contains('برة ساعات العمل')
        ? (h == 'closed' ? ' (إجازة النهاردة)' : ' (النهاردة $h)')
        : '';
    return 'عند العميل: مقفول - ${rs.join('، ')}$hs';
  }

  Widget _sw(String label, bool v, ValueChanged<bool> on) =>
      Row(mainAxisSize: MainAxisSize.min, children: [Switch(value: v, onChanged: on), Text(label)]);
}

class _RestaurantForm extends StatefulWidget {
  final Map<String, dynamic>? r;
  final _Data d;
  const _RestaurantForm(this.r, this.d);
  @override
  State<_RestaurantForm> createState() => _RestaurantFormState();
}

class _RestaurantFormState extends State<_RestaurantForm> {
  late final _name = TextEditingController(text: widget.r?['name'] as String? ?? '');
  late final _slug = TextEditingController(text: widget.r?['slug'] as String? ?? '');
  late final _phone = TextEditingController(text: widget.r?['phone'] as String? ?? '');
  late final _addr = TextEditingController(text: widget.r?['address'] as String? ?? '');
  late final _logo = TextEditingController(text: widget.r?['logo_url'] as String? ?? '');
  late final _cover = TextEditingController(text: widget.r?['cover_url'] as String? ?? '');
  late final _cuisine = TextEditingController(text: widget.r?['cuisine'] as String? ?? '');
  late final _dtMin = TextEditingController(text: '${widget.r?['delivery_time_min'] ?? ''}');
  late final _dtMax = TextEditingController(text: '${widget.r?['delivery_time_max'] ?? ''}');
  late final _newDays = TextEditingController(text: '${widget.r?['new_badge_days'] ?? 30}');
  late final _bAr = TextEditingController(text: widget.r?['badge_text_ar'] as String? ?? '');
  late final _bEn = TextEditingController(text: widget.r?['badge_text_en'] as String? ?? '');
  late final _bColor = TextEditingController(text: widget.r?['badge_color'] as String? ?? '');
  final _logoPend = PendingImage();
  final _coverPend = PendingImage();
  bool _busy = false;
  int? _gov;
  String? _dist;
  String? _area;

  @override
  void initState() {
    super.initState();
    _gov = widget.r?['governorate_id'] as int?;
    _dist = widget.r?['district_id'] as String?;
    _area = widget.r?['area_id'] as String?;
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _slug.text.trim().isEmpty) {
      toast(context, 'الاسم والرابط (slug) مطلوبين', error: true);
      return;
    }
    final tMin = int.tryParse(_dtMin.text.trim());
    final tMax = int.tryParse(_dtMax.text.trim());
    final nd = int.tryParse(_newDays.text.trim());
    if ((_dtMin.text.trim().isNotEmpty && tMin == null) || (_dtMax.text.trim().isNotEmpty && tMax == null) || (tMin == null) != (tMax == null)) {
      toast(context, 'وقت التوصيل: اكتب من وإلى بالدقايق (أرقام) أو سيبهم فاضيين', error: true);
      return;
    }
    if (tMin != null && tMax != null && tMax < tMin) {
      toast(context, 'وقت التوصيل: الحد الأقصى لازم يكون أكبر من الأدنى', error: true);
      return;
    }
    if (nd == null || nd < 0 || nd > 365) {
      toast(context, 'مدة شارة "جديد": رقم من 0 إلى 365 يوم', error: true);
      return;
    }
    final bc = _bColor.text.trim();
    if (bc.isNotEmpty && !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(bc)) {
      toast(context, 'لون الشارة: اكتب كود زي #E53935 أو اختار من الألوان', error: true);
      return;
    }
    final body = {
      'badge_text_ar': _bAr.text.trim().isEmpty ? null : _bAr.text.trim(),
      'badge_text_en': _bEn.text.trim().isEmpty ? null : _bEn.text.trim(),
      'badge_color': bc.isEmpty ? null : bc,
      'cuisine': _cuisine.text.trim().isEmpty ? null : _cuisine.text.trim(),
      'delivery_time_min': tMin,
      'delivery_time_max': tMax,
      'new_badge_days': nd,
      'name': _name.text.trim(),
      'slug': _slug.text.trim().toLowerCase(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'address': _addr.text.trim().isEmpty ? null : _addr.text.trim(),
      'logo_url': _logo.text.trim().isEmpty ? null : _logo.text.trim(),
      'governorate_id': _gov,
      'district_id': _dist,
      'area_id': _area,
      'cover_url': _cover.text.trim().isEmpty ? null : _cover.text.trim(),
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

  Widget _f(String l, TextEditingController c, {bool ltr = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          textDirection: ltr ? TextDirection.ltr : null,
          decoration: InputDecoration(labelText: l, border: const OutlineInputBorder(), isDense: true),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.r == null ? 'مطعم جديد' : 'تعديل المطعم'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _f('اسم المطعم', _name),
            _f('الرابط (slug بالإنجليزي)', _slug, ltr: true),
            _f('التليفون', _phone, ltr: true),
            _f('العنوان', _addr),
            _f('التصنيف (افصل بفاصلة، مثال: عربي، مشويات)', _cuisine),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Expanded(
                    child: TextField(
                        controller: _dtMin,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'وقت التوصيل من (دقيقة)', border: OutlineInputBorder(), isDense: true))),
                const SizedBox(width: 8),
                Expanded(
                    child: TextField(
                        controller: _dtMax,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'إلى (دقيقة)', border: OutlineInputBorder(), isDense: true))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                  controller: _newDays,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'شارة "جديد" تظهر كام يوم من إضافة المطعم (0 = بدون شارة)', border: OutlineInputBorder(), isDense: true)),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Expanded(
                    child: TextField(
                        controller: _bAr,
                        maxLength: 20,
                        decoration: const InputDecoration(labelText: 'نص الشارة بالعربي (فاضي = شارة "جديد" تلقائي)', border: OutlineInputBorder(), isDense: true))),
                const SizedBox(width: 8),
                Expanded(
                    child: TextField(
                        controller: _bEn,
                        maxLength: 20,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(labelText: 'Badge text (English)', border: OutlineInputBorder(), isDense: true))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                for (final c in const ['#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#6D4C41', '#212121'])
                  InkWell(
                    onTap: () => setState(() => _bColor.text = c),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                          color: Color(int.parse('FF${c.substring(1)}', radix: 16)),
                          shape: BoxShape.circle,
                          border: Border.all(color: _bColor.text.toUpperCase() == c ? Colors.black : Colors.black12, width: _bColor.text.toUpperCase() == c ? 3 : 1)),
                    ),
                  ),
                SizedBox(
                    width: 150,
                    child: TextField(
                        controller: _bColor,
                        onChanged: (_) => setState(() {}),
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(labelText: 'لون الشارة (#RRGGBB)', border: OutlineInputBorder(), isDense: true))),
                TextButton(onPressed: () => setState(() => _bColor.text = ''), child: const Text('لون افتراضي')),
              ]),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text('مكان المطعم (بيظهر للعميل عشان يعرف الأقرب له)',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              initialValue: _gov,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'المحافظة', isDense: true, border: const OutlineInputBorder()),
              items: [
                for (final g in widget.d.governorates)
                  DropdownMenuItem(value: g['id'] as int, child: Text('${g['name_ar']}')),
              ],
              onChanged: (v) => setState(() {
                _gov = v;
                _dist = null;
                _area = null;
              }),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('fd$_gov'),
              initialValue: _dist,
              isExpanded: true,
              decoration: InputDecoration(labelText: 'الحي', hintText: _gov == null ? 'اختار المحافظة الأول' : 'اختار الحي', isDense: true, border: const OutlineInputBorder()),
              items: [
                for (final x in widget.d.districts.where((x) => x['governorate_id'] == _gov))
                  DropdownMenuItem(value: x['id'] as String, child: Text('${x['name_ar']}')),
              ],
              onChanged: (v) => setState(() {
                _dist = v;
                _area = null;
              }),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('fa$_dist'),
              initialValue: _area,
              isExpanded: true,
              decoration: InputDecoration(labelText: 'المنطقة', hintText: _dist == null ? 'اختار الحي الأول' : 'اختار المنطقة', isDense: true, border: const OutlineInputBorder()),
              items: [
                for (final a in widget.d.areas.where((a) => a['district_id'] == _dist))
                  DropdownMenuItem(value: a['id'] as String, child: Text('${a['name_ar']}')),
              ],
              onChanged: _dist == null ? null : (v) => setState(() => _area = v),
            ),
            const SizedBox(height: 10),
            const Align(alignment: Alignment.centerRight, child: Text('الشعار (اللوجو)')),
            const SizedBox(height: 6),
            ImageField(
                controller: _logo, restaurantId: widget.r?['id'] as String?, kind: 'logo', pending: _logoPend, label: 'الشعار'),
            const SizedBox(height: 14),
            const Align(alignment: Alignment.centerRight, child: Text('صورة الغلاف')),
            const SizedBox(height: 6),
            ImageField(
                controller: _cover, restaurantId: widget.r?['id'] as String?, kind: 'cover', pending: _coverPend, label: 'الغلاف'),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('حفظ')),
      ],
    );
  }
}

class _SubForm extends StatefulWidget {
  final List<Map<String, dynamic>> plans;
  final Map<String, dynamic> r;
  final Map<String, dynamic>? cur;
  const _SubForm(this.plans, this.r, this.cur);
  @override
  State<_SubForm> createState() => _SubFormState();
}

class _SubFormState extends State<_SubForm> {
  String? _plan;
  late DateTime _start;
  late DateTime _end;
  late String _status;
  late final _note = TextEditingController(text: widget.cur?['payment_note'] as String? ?? '');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final c = widget.cur;
    _plan = c?['plan_id'] as String? ?? (widget.plans.isNotEmpty ? widget.plans.first['id'] as String : null);
    _start = DateTime.tryParse('${c?['starts_at']}')?.toLocal() ?? DateTime.now();
    _end = DateTime.tryParse('${c?['ends_at']}')?.toLocal() ?? _addMonths(DateTime.now(), 1);
    _status = c?['status'] as String? ?? 'active';
  }

  DateTime _addMonths(DateTime d, int m) {
    final total = d.month - 1 + m;
    final y = d.year + total ~/ 12;
    final mo = total % 12 + 1;
    final lastDay = DateTime(y, mo + 1, 0).day;
    return DateTime(y, mo, d.day > lastDay ? lastDay : d.day, d.hour, d.minute);
  }

  Future<void> _pick(bool start) async {
    final d = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => start ? _start = d : _end = d);
  }

  Future<void> _save({required bool asNew}) async {
    if (_plan == null) {
      toast(context, 'اختار خطة', error: true);
      return;
    }
    if (!_end.isAfter(_start)) {
      toast(context, 'تاريخ النهاية لازم يكون بعد البداية', error: true);
      return;
    }
    final body = {
      'restaurant_id': widget.r['id'],
      'plan_id': _plan,
      'status': _status,
      'starts_at': _start.toUtc().toIso8601String(),
      'ends_at': _end.toUtc().toIso8601String(),
      'payment_note': _note.text.trim().isEmpty ? null : _note.text.trim(),
    };
    setState(() => _busy = true);
    try {
      if (asNew || widget.cur == null) {
        await Api.i.create('subscriptions', body);
      } else {
        body.remove('restaurant_id');
        await Api.i.update('subscriptions', widget.cur!['id'] as String, body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final durMins = _end.difference(_start).inMinutes;
    final months = (durMins / (30.4 * 1440)).round();
    final durLabel = durMins < 60
        ? '$durMins دقيقة'
        : durMins < 1440
            ? 'حوالي ${(durMins / 60).round()} ساعة'
            : durMins < 30 * 1440
                ? 'حوالي ${(durMins / 1440).ceil()} يوم'
                : 'حوالي $months شهر';
    return AlertDialog(
      title: Text('اشتراك ${widget.r['name']}'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            DropdownButtonFormField<String>(
              initialValue: _plan,
              decoration: const InputDecoration(labelText: 'الخطة', border: OutlineInputBorder(), isDense: true),
              items: [
                for (final p in widget.plans)
                  DropdownMenuItem(value: p['id'] as String, child: Text('${p['name']} - ${money(p['monthly_price'])}/شهر')),
              ],
              onChanged: (v) => setState(() => _plan = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'الحالة', border: OutlineInputBorder(), isDense: true),
              items: const [
                DropdownMenuItem(value: 'active', child: Text('نشط')),
                DropdownMenuItem(value: 'expired', child: Text('منتهي')),
                DropdownMenuItem(value: 'cancelled', child: Text('ملغي')),
              ],
              onChanged: (v) => setState(() => _status = v ?? 'active'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => _pick(true), child: Text('من: ${dOnly(_start.toIso8601String())}'))),
              const SizedBox(width: 8),
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => _pick(false), child: Text('إلى: ${dOnly(_end.toIso8601String())}'))),
            ]),
            const SizedBox(height: 8),
            Text('المدة: $durLabel', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, children: [
              for (final m in [1, 3, 6, 12])
                ActionChip(
                  label: Text(m == 12 ? 'سنة' : '$m شهر'),
                  onPressed: () => setState(() => _end = _addMonths(_start, m)),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'ملاحظة دفع', border: OutlineInputBorder(), isDense: true),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        if (widget.cur != null)
          OutlinedButton(onPressed: _busy ? null : () => _save(asNew: true), child: const Text('إضافة اشتراك جديد')),
        FilledButton(
            onPressed: _busy ? null : () => _save(asNew: false),
            child: Text(widget.cur != null ? 'حفظ التعديل' : 'حفظ')),
      ],
    );
  }
}


class _HoursForm extends StatefulWidget {
  final Map<String, dynamic> r;
  final List<Map<String, dynamic>> hours;
  const _HoursForm(this.r, this.hours);
  @override
  State<_HoursForm> createState() => _HoursFormState();
}

class _HoursFormState extends State<_HoursForm> {
  static const _names = ['الأحد', 'الاتنين', 'التلات', 'الأربع', 'الخميس', 'الجمعة', 'السبت'];
  // Database days: 0 = Sunday ... 6 = Saturday.
  late final List<bool> _closed;
  late final List<TimeOfDay> _open;
  late final List<TimeOfDay> _close;
  bool _always = false;
  bool _busy = false;

  static TimeOfDay _parse(dynamic v, TimeOfDay d) {
    final p = '${v ?? ''}'.split(':');
    if (p.length < 2) return d;
    return TimeOfDay(hour: int.tryParse(p[0]) ?? d.hour, minute: int.tryParse(p[1]) ?? d.minute);
  }

  @override
  void initState() {
    super.initState();
    _always = widget.hours.isEmpty;
    _closed = List.filled(7, false);
    _open = List.filled(7, const TimeOfDay(hour: 10, minute: 0));
    _close = List.filled(7, const TimeOfDay(hour: 23, minute: 59));
    for (final h in widget.hours) {
      final d = h['day_of_week'] as int;
      _closed[d] = h['is_closed'] == true;
      _open[d] = _parse(h['opens_at'], _open[d]);
      _close[d] = _parse(h['closes_at'], _close[d]);
    }
  }

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(int d, bool open) async {
    final t = await showTimePicker(context: context, initialTime: open ? _open[d] : _close[d]);
    if (t == null) return;
    setState(() => open ? _open[d] = t : _close[d] = t);
  }

  void _copyFirst() {
    setState(() {
      for (var i = 0; i < 7; i++) {
        _closed[i] = _closed[0];
        _open[i] = _open[0];
        _close[i] = _close[0];
      }
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final rows = [
        for (var d = 0; d < 7; d++)
          {
            'day_of_week': d,
            'is_closed': _always ? false : _closed[d],
            'opens_at': _always ? '00:00' : (_closed[d] ? null : _fmt(_open[d])),
            'closes_at': _always ? '23:59' : (_closed[d] ? null : _fmt(_close[d])),
          }
      ];
      await Api.i.putHours(widget.r['id'] as String, rows);
      if (mounted) {
        toast(context, 'اتحفظت ساعات العمل');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('ساعات عمل ${widget.r['name']}'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('شغال 24 ساعة كل يوم'),
              value: _always,
              onChanged: (v) => setState(() => _always = v),
            ),
            if (!_always) ...[
              const Align(
                  alignment: Alignment.centerRight,
                  child: Text('لو الإغلاق بعد منتصف الليل (مثلا من 18:00 لـ 02:00) اكتبه عادي.',
                      style: TextStyle(fontSize: 12, color: Colors.grey))),
              for (var d = 0; d < 7; d++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    SizedBox(width: 60, child: Text(_names[d], style: const TextStyle(fontWeight: FontWeight.w600))),
                    Switch(value: !_closed[d], onChanged: (v) => setState(() => _closed[d] = !v)),
                    if (_closed[d])
                      const Expanded(child: Text('إجازة', style: TextStyle(color: Colors.grey)))
                    else ...[
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () => _pickTime(d, true), child: Text('من ${_fmt(_open[d])}'))),
                      const SizedBox(width: 6),
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () => _pickTime(d, false), child: Text('إلى ${_fmt(_close[d])}'))),
                    ],
                  ]),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _copyFirst, child: const Text('انسخ إعدادات الأحد على كل الأيام')),
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('حفظ')),
      ],
    );
  }
}
