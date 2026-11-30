import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

/// المحافظات والمناطق: الأدمن بيضيف ويعدل ويحذف المنطقة،
/// والعميل بيشوف نفس الشجرة في الموقع عشان يعرف المطاعم اللي بتوصل عنده.
class LocationsPage extends StatefulWidget {
  const LocationsPage({super.key});
  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocData {
  final List<Map<String, dynamic>> governorates, areas, zones;
  _LocData(this.governorates, this.areas, this.zones);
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
          Api.i.list('areas'),
          Api.i.list('zones'),
        ]);
        return _LocData(
          ((g as Map)['governorates'] as List).cast<Map<String, dynamic>>(),
          r[0], r[1],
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

  List<Map<String, dynamic>> _areas(_LocData d) =>
      d.areas.where((x) => x['governorate_id'] == _gov).toList();

  int _zonesOf(_LocData d, String areaId) => d.zones.where((z) => z['area_id'] == areaId).length;

  Future<void> _editArea(Map<String, dynamic>? area) async {
    final name = TextEditingController(text: area?['name_ar'] as String? ?? '');
    final nameEn = TextEditingController(text: area?['name_en'] as String? ?? '');
    final ok = await showForm(context, area == null ? 'منطقة جديدة' : 'تعديل المنطقة', [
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
        await Api.i.create('areas', {'governorate_id': _gov, 'is_active': true, ...body});
      } else {
        await Api.i.update('areas', area['id'] as String, body);
      }
    }, done: area == null ? 'اتضافت المنطقة' : 'اتحفظ');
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
      PageHeader('المحافظات والمناطق', actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
      ]),
      Expanded(
        child: Loader<_LocData>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final areas = _areas(d);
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
                    onPressed: () => _editArea(null),
                    icon: const Icon(Icons.add),
                    label: const Text('منطقة جديدة')),
              ]),
              const SizedBox(height: 12),
              if (areas.isEmpty) emptyState('مفيش مناطق في المحافظة دي. ضيف منطقة الأول.'),
              for (final area in areas) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 4, 6, 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ResTile(
                        leading: const Icon(Icons.location_city_outlined),
                        title: Text('${area['name_ar']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(_zonesOf(d, area['id'] as String) > 0
                            ? '${_zonesOf(d, area['id'] as String)} منطقة توصيل'
                            : 'مش مستخدمة في توصيل'),
                        actions: [
                          IconButton(onPressed: () => _editArea(area), icon: const Icon(Icons.edit_outlined), tooltip: 'تعديل'),
                          IconButton(onPressed: () => _deleteArea(d, area), icon: const Icon(Icons.delete_outline), tooltip: 'مسح'),
                        ],
                      ),
                    ]),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              const Text(
                'العميل بيشوف المحافظة ثم المنطقة، وبعدها المطاعم اللي بتوصل للمنطقة دي.',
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
