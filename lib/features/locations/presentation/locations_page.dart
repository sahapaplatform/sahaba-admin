import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

/// المحافظات والأحياء والمناطق: الأدمن بيضيف ويعدل ويحذف الحي والمنطقة،
/// والعميل بيشوف نفس الشجرة في الموقع عشان يعرف المطاعم اللي بتوصل عنده.
class LocationsPage extends StatefulWidget {
  const LocationsPage({super.key});
  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocData {
  final List<Map<String, dynamic>> governorates, districts, areas, zones;
  _LocData(this.governorates, this.districts, this.areas, this.zones);
}

class _LocationsPageState extends State<LocationsPage> {
  int _gov = 3;
  Future<_LocData>? _f;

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
          Api.i.list('districts'),
          Api.i.list('areas'),
          Api.i.list('zones'),
        ]);
        return _LocData(
          ((g as Map)['governorates'] as List).cast<Map<String, dynamic>>(),
          r[0], r[1], r[2],
        );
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

  List<Map<String, dynamic>> _districts(_LocData d) =>
      d.districts.where((x) => x['governorate_id'] == _gov).toList();

  List<Map<String, dynamic>> _areas(_LocData d, String districtId) =>
      d.areas.where((x) => x['district_id'] == districtId).toList();

  int _zonesOf(_LocData d, String areaId) => d.zones.where((z) => z['area_id'] == areaId).length;

  Future<void> _editDistrict(Map<String, dynamic>? dist) async {
    final name = TextEditingController(text: dist?['name_ar'] as String? ?? '');
    final nameEn = TextEditingController(text: dist?['name_en'] as String? ?? '');
    final ok = await showForm(context, dist == null ? 'حي جديد' : 'تعديل الحي', [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الحي (عربي)')),
      TextField(controller: nameEn, decoration: const InputDecoration(labelText: 'الاسم بالإنجليزي (اختياري)'), textDirection: TextDirection.ltr),
    ]);
    if (!ok) return;
    final n = name.text.trim();
    if (n.isEmpty) {
      toast(context, 'اكتب اسم الحي', error: true);
      return;
    }
    _guard(() async {
      final body = {
        'name_ar': n,
        'name_en': nameEn.text.trim().isEmpty ? null : nameEn.text.trim(),
      };
      if (dist == null) {
        await Api.i.create('districts', {'governorate_id': _gov, 'is_active': true, ...body});
      } else {
        await Api.i.update('districts', dist['id'] as String, body);
      }
    }, done: dist == null ? 'اتضاف الحي' : 'اتحفظ');
  }

  Future<void> _editArea(Map<String, dynamic> dist, Map<String, dynamic>? area) async {
    final name = TextEditingController(text: area?['name_ar'] as String? ?? '');
    final nameEn = TextEditingController(text: area?['name_en'] as String? ?? '');
    final ok = await showForm(context, area == null ? 'منطقة جديدة في ${dist['name_ar']}' : 'تعديل المنطقة', [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم المنطقة (عربي)')),
      TextField(controller: nameEn, decoration: const InputDecoration(labelText: 'الاسم بالإنجليزي (اختياري)'), textDirection: TextDirection.ltr),
    ]);
    if (!ok) return;
    final n = name.text.trim();
    if (n.isEmpty) {
      toast(context, 'اكتب اسم المنطقة', error: true);
      return;
    }
    _guard(() async {
      final body = {
        'name_ar': n,
        'name_en': nameEn.text.trim().isEmpty ? null : nameEn.text.trim(),
      };
      if (area == null) {
        await Api.i.create('areas', {'governorate_id': _gov, 'district_id': dist['id'], 'is_active': true, ...body});
      } else {
        await Api.i.update('areas', area['id'] as String, body);
      }
    }, done: area == null ? 'اتضافت المنطقة' : 'اتحفظ');
  }

  Future<void> _deleteDistrict(_LocData d, Map<String, dynamic> dist) async {
    final areas = _areas(d, dist['id'] as String);
    if (areas.isNotEmpty) {
      toast(context, 'الحي فيه ${areas.length} منطقة. امسح المناطق الأول.', error: true);
      return;
    }
    if (!await confirmDialog(context, 'مسح ${dist['name_ar']}؟', ok: 'مسح')) return;
    _guard(() => Api.i.remove('districts', dist['id'] as String), done: 'اتمسح');
  }

  Future<void> _deleteArea(_LocData d, Map<String, dynamic> area) async {
    final n = _zonesOf(d, area['id'] as String);
    if (n > 0) {
      toast(context, 'المنطقة مستخدمة في $n منطقة توصيل. امسحها من صفحة مناطق التوصيل الأول.', error: true);
      return;
    }
    if (!await confirmDialog(context, 'مسح ${area['name_ar']}؟', ok: 'مسح')) return;
    _guard(() => Api.i.remove('areas', area['id'] as String), done: 'اتمسحت');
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
      PageHeader('المحافظات والأحياء والمناطق', actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
      ]),
      Expanded(
        child: Loader<_LocData>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final dists = _districts(d);
            return ListView(padding: pagePad(context), children: [
              Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                SizedBox(
                  width: 240,
                  child: DropdownButtonFormField<int>(
                    initialValue: _gov,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'المحافظة', isDense: true, border: OutlineInputBorder()),
                    items: [
                      for (final g in d.governorates)
                        DropdownMenuItem(value: g['id'] as int, child: Text('${g['name_ar']}')),
                    ],
                    onChanged: (v) => setState(() => _gov = v ?? _gov),
                  ),
                ),
                FilledButton.icon(
                    onPressed: () => _editDistrict(null),
                    icon: const Icon(Icons.add),
                    label: const Text('حي جديد')),
              ]),
              const SizedBox(height: 12),
              if (dists.isEmpty) emptyState('مفيش أحياء في المحافظة دي. ضيف حي الأول.'),
              for (final dist in dists) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 4, 6, 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ResTile(
                        leading: const Icon(Icons.location_city_outlined),
                        title: Text('${dist['name_ar']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${_areas(d, dist['id'] as String).length} منطقة'),
                        actions: [
                          TextButton.icon(
                              onPressed: () => _editArea(dist, null),
                              icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                              label: const Text('منطقة')),
                          IconButton(onPressed: () => _editDistrict(dist), icon: const Icon(Icons.edit_outlined), tooltip: 'تعديل'),
                          IconButton(onPressed: () => _deleteDistrict(d, dist), icon: const Icon(Icons.delete_outline), tooltip: 'مسح'),
                        ],
                      ),
                      if (_areas(d, dist['id'] as String).isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: Text('مفيش مناطق في الحي ده', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ),
                      for (final a in _areas(d, dist['id'] as String))
                        ResTile(
                          dense: true,
                          leading: const Icon(Icons.place_outlined, size: 18),
                          title: Text('${a['name_ar']}'),
                          subtitle: Text(_zonesOf(d, a['id'] as String) > 0
                              ? '${_zonesOf(d, a['id'] as String)} منطقة توصيل'
                              : 'مش مستخدمة في توصيل'),
                          actions: [
                            IconButton(onPressed: () => _editArea(dist, a), icon: const Icon(Icons.edit_outlined, size: 18), tooltip: 'تعديل'),
                            IconButton(onPressed: () => _deleteArea(d, a), icon: const Icon(Icons.delete_outline, size: 18), tooltip: 'مسح'),
                          ],
                        ),
                    ]),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              const Text(
                'العميل بيشوف المحافظة ثم الحي ثم المنطقة، وبعدها المطاعم اللي بتوصل للمنطقة دي.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ]);
          },
        ),
      ),
    ]),
    );
  }
}
