import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

class ZonesPage extends StatefulWidget {
  const ZonesPage({super.key});
  @override
  State<ZonesPage> createState() => _ZonesPageState();
}

class _ZonesData {
  final List<Map<String, dynamic>> zones, areas, districts;
  _ZonesData(this.zones, this.areas, this.districts);
}

class _ZonesPageState extends State<ZonesPage> {
  List<Map<String, dynamic>> _rs = [];
  List<Map<String, dynamic>> _govs = [];
  String? _rid;
  Future<_ZonesData>? _f;

  @override
  void initState() {
    super.initState();
    () async {
      try {
        final r = await Api.i.list('restaurants');
        final g = await Api.i.get('governorates');
        if (!mounted) return;
        setState(() {
          _rs = r;
          _govs = ((g as Map)['governorates'] as List).cast<Map<String, dynamic>>();
          if (r.isNotEmpty) _rid = r.first['id'] as String;
        });
        _load();
      } catch (e) {
        if (mounted) toast(context, errText(e), error: true);
      }
    }();
  }

  void _load() {
    if (_rid == null) return;
    setState(() {
      _f = () async {
        final z = await Api.i.list('zones', query: {'restaurant_id': _rid!});
        final a = await Api.i.list('areas');
        final d = await Api.i.list('districts');
        return _ZonesData(z, a, d);
      }();
    });
  }

  Future<void> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  String _path(_ZonesData d, dynamic areaId) {
    final a = d.areas.where((x) => x['id'] == areaId);
    if (a.isEmpty) return '';
    final g = _govs.where((x) => x['id'] == a.first['governorate_id']);
    final dist = d.districts.where((x) => x['id'] == a.first['district_id']);
    return [
      if (g.isNotEmpty) g.first['name_ar'],
      if (dist.isNotEmpty) dist.first['name_ar'],
      a.first['name_ar'],
    ].join(' · ');
  }

  Future<void> _add(_ZonesData d) async {
    int? gov = _govs.isEmpty ? null : (_govs.firstWhere((g) => g['id'] == 3, orElse: () => _govs.first)['id'] as int);
    String? dist;
    String? areaId;
    final newName = TextEditingController();
    final fee = TextEditingController();
    final taken = d.zones.map((z) => z['area_id']).toSet();
    final ok = await showDialogChecked(
      () {
        final f = num.tryParse(fee.text.trim());
        return (areaId == null || f == null || f < 0 || (areaId == '__new' && newName.text.trim().isEmpty))
            ? 'اختار الحي والمنطقة واكتب السعر'
            : null;
      },
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
        final dists = d.districts.where((x) => x['governorate_id'] == gov).toList();
        final areas = d.areas
            .where((a) => a['district_id'] == dist && !taken.contains(a['id']))
            .toList();
        return AlertDialog(
          title: const Text('منطقة توصيل جديدة'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<int>(
                  initialValue: gov,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'المحافظة'),
                  items: [for (final g in _govs) DropdownMenuItem(value: g['id'] as int, child: Text('${g['name_ar']}'))],
                  onChanged: (v) => set(() {
                    gov = v;
                    dist = null;
                    areaId = null;
                  }),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: ValueKey('d$gov'),
                  initialValue: dist,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'الحي'),
                  items: [for (final x in dists) DropdownMenuItem(value: x['id'] as String, child: Text('${x['name_ar']}'))],
                  onChanged: (v) => set(() {
                    dist = v;
                    areaId = null;
                  }),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: ValueKey('a$dist'),
                  initialValue: areaId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'المنطقة'),
                  items: [
                    for (final a in areas) DropdownMenuItem(value: a['id'] as String, child: Text('${a['name_ar']}')),
                    if (dist != null) const DropdownMenuItem(value: '__new', child: Text('+ منطقة جديدة')),
                  ],
                  onChanged: (v) => set(() => areaId = v),
                ),
                if (areaId == '__new')
                  TextField(controller: newName, decoration: const InputDecoration(labelText: 'اسم المنطقة الجديدة')),
                numField(fee, 'سعر التوصيل (ج.م)'),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        );
      }),
    );
    if (ok != true) return;
    final f = num.tryParse(fee.text.trim());
    if (areaId == null || f == null || f < 0 || (areaId == '__new' && newName.text.trim().isEmpty)) {
      toast(context, 'اختار الحي والمنطقة واكتب السعر', error: true);
      return;
    }
    _guard(() async {
      var aid = areaId!;
      if (aid == '__new') {
        final a = await Api.i.create('areas', {
          'governorate_id': gov,
          'district_id': dist,
          'name_ar': newName.text.trim(),
          'name_en': newName.text.trim(),
          'is_active': true,
        });
        aid = a['id'] as String;
      }
      await Api.i.create('zones', {'restaurant_id': _rid, 'area_id': aid, 'delivery_fee': f, 'is_active': true});
    }, done: 'اتضافت');
  }

  Future<void> _editFee(Map<String, dynamic> z) async {
    final fee = TextEditingController(text: '${numOf(z['delivery_fee'])}');
    final ok = await showForm(context, 'سعر توصيل ${z['zone_name']}', [numField(fee, 'السعر (ج.م)')]);
    if (!ok) return;
    final f = num.tryParse(fee.text.trim());
    if (f == null || f < 0) return;
    _guard(() => Api.i.update('zones', z['id'] as String, {'delivery_fee': f}), done: 'اتحفظ');
  }

  Future<void> _del(Map<String, dynamic> z) async {
    if (!await confirmDialog(context, 'مسح منطقة ${z['zone_name']}؟', ok: 'مسح')) return;
    _guard(() => Api.i.remove('zones', z['id'] as String), done: 'اتمسحت');
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('مناطق التوصيل', actions: [
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            allowAll: false,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        const SizedBox(width: 8),
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
      ]),
      Expanded(
        child: _rid == null
            ? emptyPage('اختار مطعم')
            : Loader<_ZonesData>(
                future: _f,
                onRetry: _load,
                builder: (d) => ListView(padding: pagePad(context), children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                        onPressed: () => _add(d), icon: const Icon(Icons.add), label: const Text('منطقة')),
                  ),
                  const SizedBox(height: 8),
                  if (d.zones.isEmpty) emptyState('مفيش مناطق توصيل للمطعم ده'),
                  for (final z in d.zones)
                    Card(
                      child: ResTile(
                        title: Text('${z['zone_name']}'),
                        subtitle: Text(_path(d, z['area_id'])),
                        actions: [
                          TextButton(onPressed: () => _editFee(z), child: Text(money(z['delivery_fee']))),
                          Switch(
                            value: z['is_active'] == true,
                            onChanged: (v) => _guard(() => Api.i.update('zones', z['id'] as String, {'is_active': v})),
                          ),
                          IconButton(onPressed: () => _del(z), icon: const Icon(Icons.delete_outline)),
                        ],
                      ),
                    ),
                ]),
              ),
      ),
    ]),
    );
  }
}
