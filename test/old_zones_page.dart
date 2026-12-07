// نسخة من صفحة مناطق التشغيل قبل الـrefactor، بتقرا داتا فيك — عشان صورة «قبل».
// التغيير الوحيد: setState(() => x = y) اتحوّل لبلوك (assertion فى الـdebug بس)،
// ونداءات Api.i اتحوّلت لـfake محلى بيرجّع نفس شكل الداتا.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';


/// داتا فيك للـ«قبل»: نفس الشكل اللى الـAPI بترجّعه.
final beforeZonesApi = _BeforeZonesApi();

const kZonesSample = <Map<String, dynamic>>[
  {
    'id': 'z1',
    'name_ar': 'الإسكندرية',
    'polygon': [
      [31.20, 29.92],
      [31.26, 29.99],
      [31.15, 30.02],
    ],
    'is_open': true,
  },
  {
    'id': 'z2',
    'name_ar': 'القاهرة',
    'polygon': [
      [30.03, 31.24],
      [30.09, 31.30],
      [30.01, 31.32],
      [29.97, 31.26],
    ],
    'is_open': false,
  },
];

class _BeforeZonesApi {
  Future<List<Map<String, dynamic>>> list(String path) async =>
      kZonesSample.map((z) => Map<String, dynamic>.from(z)).toList();

  Future<void> create(String path, Map<String, dynamic> body) async {}

  Future<void> update(String path, String id, Map<String, dynamic> body) async {}

  Future<void> remove(String path, String id) async {}

  void clearCache() {}
}

/// مناطق التشغيل (٧ ديسمبر ٢٠٢٦): تغطية سحابة نفسها، مش تغطية متجر.
/// المنطقة مضلع بيرسمه الأدمن بكورنرز على الخريطة. العميل جوه أي منطقة مفتوحة بيطلب عادي،
/// وبره كل المناطق المفتوحة بيشوف رسالة إننا مش بنوصّل منطقته لسه، والسيرفر بيرفض الطلب والاقتباس.
/// مدى توصيل كل متجر ورسومه زي ما هم بالظبط — الشاشة دي مابتلمسهمش.
class OldZonesPage extends StatefulWidget {
  const OldZonesPage({super.key});
  @override
  State<OldZonesPage> createState() => _OldZonesPageState();
}

class _OldZonesPageState extends State<OldZonesPage> {
  Future<List<Map<String, dynamic>>>? _f;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = beforeZonesApi.list('service-zones');
    });
  }

  Future<void> _reload() async {
    beforeZonesApi.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  Future<void> _edit(Map<String, dynamic>? zone) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => OldZoneForm(zone));
    if (ok == true) {
      beforeZonesApi.clearCache();
      _load();
    }
  }

  Future<void> _toggle(Map<String, dynamic> z, bool v) async {
    try {
      await beforeZonesApi.update('service-zones', '${z['id']}', {'is_open': v});
      if (mounted) toast(context, v ? kZoneOpened : kZoneClosedMsg);
      beforeZonesApi.clearCache();
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> z) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$kZoneDelete "${z['name_ar']}"؟'),
        content: const Text(kZoneDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kDeleteIt)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await beforeZonesApi.remove('service-zones', '${z['id']}');
      if (mounted) toast(context, kZoneDeleted);
      beforeZonesApi.clearCache();
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(kNavZones, actions: [
          IconButton(onPressed: () { beforeZonesApi.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: kRefresh),
          const SizedBox(width: 8),
          FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add_location_alt_outlined), label: const Text(kZoneNew)),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: _f,
            onRetry: _load,
            builder: (list) {
              if (list.isEmpty) return emptyPage(kZonesEmpty);
              return ListView(padding: pagePad(context), children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(kZonesTip, style: const TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                ),
                for (final z in list)
                  Card(
                    child: ResTile(
                      leading: Icon(Icons.map_outlined, color: z['is_open'] == true ? kBrand : Colors.grey),
                      title: Text('${z['name_ar'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text([
                        '${((z['polygon'] as List?) ?? const []).length} $kZoneCorners',
                        if (z['is_open'] == true) kZoneOpenLabel else kZoneClosedLabel,
                      ].join('  •  ')),
                      actions: [
                        Switch(value: z['is_open'] == true, onChanged: (v) => _toggle(z, v)),
                        IconButton(onPressed: () => _edit(z), icon: const Icon(Icons.edit_outlined), tooltip: kEdit),
                        IconButton(onPressed: () => _delete(z), icon: const Icon(Icons.delete_outline), tooltip: kClear),
                      ],
                    ),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

/// فورم المنطقة: اسم + كورنرز على الخريطة (اضغط تحط كورنر) + مفتوحة/مقفولة.
class OldZoneForm extends StatefulWidget {
  final Map<String, dynamic>? zone;
  const OldZoneForm(this.zone, {super.key});
  @override
  State<OldZoneForm> createState() => _OldZoneFormState();
}

class _OldZoneFormState extends State<OldZoneForm> {
  final _name = TextEditingController();
  final List<LatLng> _pts = [];
  bool _busy = false;
  bool _open = true;

  @override
  void initState() {
    super.initState();
    final z = widget.zone;
    _name.text = '${z?['name_ar'] ?? ''}';
    _open = z?['is_open'] != false;
    final poly = z?['polygon'];
    if (poly is List) {
      for (final p in poly) {
        if (p is List && p.length == 2) {
          _pts.add(LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble()));
        }
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      toast(context, kZoneNameRequired, error: true);
      return;
    }
    if (_pts.length < 3) {
      toast(context, kZoneNeed3, error: true);
      return;
    }
    setState(() => _busy = true);
    final body = <String, dynamic>{
      'name_ar': name,
      'polygon': [
        for (final p in _pts) [p.latitude, p.longitude]
      ],
      'is_open': _open,
    };
    try {
      if (widget.zone == null) {
        await beforeZonesApi.create('service-zones', body);
      } else {
        await beforeZonesApi.update('service-zones', '${widget.zone!['id']}', body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return AlertDialog(
      title: Text(widget.zone == null ? kZoneNew : kZoneEdit),
      content: SizedBox(
        width: narrow ? MediaQuery.of(context).size.width : 640,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: _name,
              maxLength: 60,
              decoration: const InputDecoration(labelText: kZoneName, counterText: ''),
            ),
            const SizedBox(height: 6),
            Text(kZoneTapHint, style: TextStyle(fontSize: 12.5, height: 1.45, color: Colors.grey.shade700)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 340,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _pts.isNotEmpty ? _pts.first : const LatLng(31.2188, 29.9411),
                    initialZoom: _pts.isNotEmpty ? 11 : 10,
                    interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom),
                    onTap: (_, p) => setState(() => _pts.add(p)),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/tiles/{z}/{x}/{y}.png',
                      fallbackUrl: 'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
                      userAgentPackageName: 'eg.sahaba.admin',
                      maxZoom: 19,
                    ),
                    if (_pts.length >= 3)
                      PolygonLayer(polygons: [
                        Polygon(
                            points: _pts,
                            color: kBrand.withValues(alpha: 0.18),
                            borderColor: kBrand,
                            borderStrokeWidth: 2),
                      ])
                    else if (_pts.length == 2)
                      PolylineLayer(polylines: [Polyline(points: _pts, strokeWidth: 2, color: kBrand)]),
                    MarkerLayer(markers: [
                      for (var i = 0; i < _pts.length; i++)
                        Marker(
                          point: _pts[i],
                          width: 26,
                          height: 26,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: kBrand,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2)),
                            child: Text('${i + 1}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Text('${_pts.length} $kZoneCorners', style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton(
                onPressed: _pts.isEmpty ? null : () => setState(() => _pts.removeLast()),
                child: const Text(kZoneUndo),
              ),
              TextButton(
                onPressed: _pts.isEmpty ? null : () => setState(_pts.clear),
                child: const Text(kZoneClearAll),
              ),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _open,
              onChanged: (v) => setState(() => _open = v),
              title: Text(_open ? kZoneOpenLabel : kZoneClosedLabel),
              subtitle: Text(kZoneSwitchHint, style: const TextStyle(fontSize: 12, height: 1.4)),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: const Text(kAuditActionCancel)),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text(kSave),
        ),
      ],
    );
  }
}
