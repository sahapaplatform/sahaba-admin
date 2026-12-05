import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// نافذة "مكان المندوب" (للأدمن بس): آخر موقع معروف على الخريطة + المسافة من المتجر ومن العميل
/// + مكانه لحظة الاستلام والتسليم. الداتا: GET admin/orders/:id/courier-location.
/// مش بتظهر لا للعميل ولا للمتجر، ومفيش تتبع مباشر: التطبيق بيبعت الموقع كل كام ثانية (إعداد) وهو معاه طلب بس.
Future<void> showCourierLocation(BuildContext context, String orderId) {
  return showDialog<void>(context: context, builder: (_) => _LocationDialog(orderId));
}
String _dist(dynamic m) {
  if (m == null) return 'مش معروفة';
  final v = numOf(m).toInt();
  return v >= 1000 ? '${(v / 1000).toStringAsFixed(1)} كم' : '$v م';
}

class _LocationDialog extends StatefulWidget {
  final String orderId;
  const _LocationDialog(this.orderId);
  @override
  State<_LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<_LocationDialog> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('مكان المندوب'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(child: CourierLocationPanel(widget.orderId)),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))],
    );
  }
}

/// نفس محتوى «مكان المندوب» لكن من غير نافذة: بيتحط جوه شاشة الطلب نفسها،
/// عشان مايبقاش فيه نافذة فوق نافذة.
class CourierLocationPanel extends StatefulWidget {
  final String orderId;
  const CourierLocationPanel(this.orderId, {super.key});
  @override
  State<CourierLocationPanel> createState() => _CourierLocationPanelState();
}

class _CourierLocationPanelState extends State<CourierLocationPanel> {
  Future<dynamic>? _f;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.get('orders/${widget.orderId}/courier-location'));

  LatLng? _pt(dynamic m) {
    if (m is! Map || m['lat'] == null || m['lng'] == null) return null;
    return LatLng(numOf(m['lat']).toDouble(), numOf(m['lng']).toDouble());
  }

  Marker _marker(LatLng p, IconData icon, Color c, {double size = 34}) => Marker(
        point: p,
        width: size,
        height: size,
        child: Icon(icon, color: c, size: size),
      );

  Marker _dot(LatLng p, Color c) => Marker(
        point: p,
        width: 16,
        height: 16,
        child: Container(decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFFFFFF), width: 2))),
      );

  Widget _legendDot(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(t, style: const TextStyle(fontSize: 12)),
      ]);

  Widget _legend(IconData i, Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 16, color: c),
        const SizedBox(width: 4),
        Text(t, style: const TextStyle(fontSize: 12)),
      ]);

  Widget _body(Map j) {
    final courier = j['courier'] as Map;
    final store = _pt(j['store']);
    final cust = _pt(j['customer']);
    final cur = _pt(courier);
    final pick = _pt(j['pickup']);
    final deliv = _pt(j['delivery']);
    final state = '${j['state']}';
    final (label, color) = switch (state) {
      'at_store' => ('واقف عند المتجر', Colors.green),
      'at_customer' => ('واقف عند العميل', Colors.green),
      'on_the_way' => ('في الطريق', Colors.blue),
      _ => ('مفيش موقع للمندوب لسه', Colors.grey),
    };
    final age = courier['age_seconds'] == null ? null : numOf(courier['age_seconds']).toInt();
    final every = numOf(j['interval_seconds']).toInt();
    final stale = age != null && age > every * 3 + 30;
    final pts = [?store, ?cust, ?cur, ?pick, ?deliv];
    final markers = <Marker>[
      if (store != null) _marker(store, Icons.storefront, const Color(0xFF0F6944)),
      if (cust != null) _marker(cust, Icons.location_on, const Color(0xFFB91C1C)),
      if (pick != null) _dot(pick, const Color(0xFFF59E0B)),
      if (deliv != null) _dot(deliv, const Color(0xFF7C3AED)),
      if (cur != null) _marker(cur, Icons.two_wheeler_outlined, const Color(0xFF1D4ED8), size: 38),
    ];
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(20)),
          child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: color)),
        ),
        Text('${courier['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 6),
      Text('المسافة من المتجر: ${_dist(j['distance_store_m'])}   •   من العميل: ${_dist(j['distance_customer_m'])}'),
      Text(
        courier['at'] == null
            ? 'مفيش موقع متسجل'
            : 'آخر تحديث: ${dt(courier['at'])}${stale ? '  (قديم، ممكن التطبيق مقفول أو الـGPS واقف)' : ''}',
        style: TextStyle(fontSize: 12.5, color: stale ? const Color(0xFFB45309) : Colors.grey.shade700),
      ),
      if (pick != null) Text('مكانه لحظة الاستلام: ${dt(j['pickup']['at'])}', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
      if (deliv != null) Text('مكانه لحظة التسليم: ${dt(j['delivery']['at'])}', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
      const SizedBox(height: 10),
      if (pts.isEmpty)
        const SizedBox(height: 120, child: Center(child: Text('مفيش إحداثيات نعرضها')))
      else
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 300,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: pts.first,
                initialZoom: 15,
                initialCameraFit: pts.length > 1
                    ? CameraFit.coordinates(coordinates: pts, padding: const EdgeInsets.all(48), maxZoom: 17)
                    : null,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/tiles/{z}/{x}/{y}.png',
                  fallbackUrl: 'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
                  userAgentPackageName: 'eg.sahaba.admin',
                  maxZoom: 19,
                ),
                MarkerLayer(markers: markers),
                const RichAttributionWidget(
                    attributions: [TextSourceAttribution('© OpenStreetMap contributors © OSM France')],
                    alignment: AttributionAlignment.bottomLeft),
              ],
            ),
          ),
        ),
      const SizedBox(height: 8),
      Wrap(spacing: 12, runSpacing: 4, children: [
        _legend(Icons.two_wheeler_outlined, const Color(0xFF1D4ED8), 'المندوب'),
        _legend(Icons.storefront, const Color(0xFF0F6944), 'المتجر'),
        _legend(Icons.location_on, const Color(0xFFB91C1C), 'العميل'),
        _legendDot(const Color(0xFFF59E0B), 'لحظة الاستلام'),
        _legendDot(const Color(0xFF7C3AED), 'لحظة التسليم'),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Text('مكان المندوب', style: TextStyle(fontWeight: FontWeight.w800)),
        const Spacer(),
        TextButton(onPressed: _load, child: const Text('تحديث')),
      ]),
      Loader<dynamic>(future: _f, onRetry: _load, builder: (j) => _body(j as Map)),
    ]);
  }
}
