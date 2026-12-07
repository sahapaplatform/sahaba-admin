// نسخة من لوحة «مكان المندوب» قبل الـrefactor — عشان صورة «قبل». التغييرات: setState بلوك، والـApi فيك.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/core/theme/app_colors.dart';
import 'package:sahaba_admin/features/couriers/presentation/location_dialog.dart';

/// نافذة "مكان المندوب" (للأدمن بس): آخر موقع معروف على الخريطة + المسافة من المتجر ومن العميل
/// + مكانه لحظة الاستلام والتسليم. الداتا: GET admin/orders/:id/courier-location.
/// مش بتظهر لا للعميل ولا للمتجر، ومفيش تتبع مباشر: التطبيق بيبعت الموقع كل كام ثانية (إعداد) وهو معاه طلب بس.
Future<void> showCourierLocation(BuildContext context, String orderId) {
  return showDialog<void>(
    context: context,
    builder: (_) => LocationDialog(orderId),
  );
}

String _dist(dynamic m) {
  if (m == null) return kUnknown;
  final v = numOf(m).toInt();
  return v >= 1000 ? '${(v / 1000).toStringAsFixed(1)} كم' : '$v م';
}

/// نفس محتوى «مكان المندوب» لكن من غير نافذة: بيتحط جوه شاشة الطلب نفسها،
/// عشان مايبقاش فيه نافذة فوق نافذة.
final beforeApi = _BeforeApi();

class _BeforeApi {
  Future<dynamic> get(String path) async => kLocationSample;
}

const kLocationSample = <String, dynamic>{
  'state': 'on_the_way',
  'interval_seconds': 30,
  'distance_store_m': 800,
  'distance_customer_m': 2400,
  'courier': {'name': 'محمود علي', 'at': '2026-12-07T09:10:00Z', 'age_seconds': 20, 'lat': 31.2600, 'lng': 29.9800},
  'store': {'lat': 31.2637, 'lng': 29.9879},
  'customer': {'lat': 31.2500, 'lng': 29.9700},
  'pickup': {'lat': 31.2637, 'lng': 29.9879, 'at': '2026-12-07T09:00:00Z'},
  'delivery': null,
};

class OldCourierLocationPanel extends StatefulWidget {
  final String orderId;
  const OldCourierLocationPanel(this.orderId, {super.key});
  @override
  State<OldCourierLocationPanel> createState() => _OldCourierLocationPanelState();
}

class _OldCourierLocationPanelState extends State<OldCourierLocationPanel> {
  Future<dynamic>? _f;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() {
    _f = beforeApi.get('orders/${widget.orderId}/courier-location');
  });

  LatLng? _pt(dynamic m) {
    if (m is! Map || m['lat'] == null || m['lng'] == null) return null;
    return LatLng(numOf(m['lat']).toDouble(), numOf(m['lng']).toDouble());
  }

  Marker _marker(LatLng p, IconData icon, Color c, {double size = 34}) =>
      Marker(
        point: p,
        width: size,
        height: size,
        child: Icon(icon, color: c, size: size),
      );

  Marker _dot(LatLng p, Color c) => Marker(
    point: p,
    width: 16,
    height: 16,
    child: Container(
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: kWhite, width: 2),
      ),
    ),
  );

  Widget _legendDot(Color c, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(t, style: const TextStyle(fontSize: 12)),
    ],
  );

  Widget _legend(IconData i, Color c, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(i, size: 16, color: c),
      const SizedBox(width: 4),
      Text(t, style: const TextStyle(fontSize: 12)),
    ],
  );

  Widget _body(Map j) {
    final courier = j['courier'] as Map;
    final store = _pt(j['store']);
    final cust = _pt(j['customer']);
    final cur = _pt(courier);
    final pick = _pt(j['pickup']);
    final deliv = _pt(j['delivery']);
    final state = '${j['state']}';
    final (label, color) = switch (state) {
      'at_store' => (kWaitingAtStore, Colors.green),
      'at_customer' => (kWaitingAtCustomer, Colors.green),
      'on_the_way' => (kOutForDelivery, Colors.blue),
      _ => (kNoCourierLocationYet, Colors.grey),
    };
    final age = courier['age_seconds'] == null
        ? null
        : numOf(courier['age_seconds']).toInt();
    final every = numOf(j['interval_seconds']).toInt();
    final stale = age != null && age > every * 3 + 30;
    final pts = [?store, ?cust, ?cur, ?pick, ?deliv];
    final markers = <Marker>[
      if (store != null) _marker(store, Icons.storefront, kBrand),
      if (cust != null) _marker(cust, Icons.location_on, kDangerDeep),
      if (pick != null) _dot(pick, kAmber),
      if (deliv != null) _dot(deliv, kViolet),
      if (cur != null)
        _marker(cur, Icons.two_wheeler_outlined, kBlueDeep, size: 38),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w800, color: color),
              ),
            ),
            Text(
              '${courier['name'] ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'المسافة من المتجر: ${_dist(j['distance_store_m'])}   •   من العميل: ${_dist(j['distance_customer_m'])}',
        ),
        Text(
          courier['at'] == null
              ? kNoLocationRecorded
              : 'آخر تحديث: ${dt(courier['at'])}${stale ? kStaleLocationSuffix : ''}',
          style: TextStyle(
            fontSize: 12.5,
            color: stale ? kAmberInk : Colors.grey.shade700,
          ),
        ),
        if (pick != null)
          Text(
            'مكانه لحظة الاستلام: ${dt(j['pickup']['at'])}',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
          ),
        if (deliv != null)
          Text(
            'مكانه لحظة التسليم: ${dt(j['delivery']['at'])}',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
          ),
        const SizedBox(height: 10),
        if (pts.isEmpty)
          const SizedBox(
            height: 120,
            child: Center(child: Text(kNoCoordinates)),
          )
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
                      ? CameraFit.coordinates(
                          coordinates: pts,
                          padding: const EdgeInsets.all(48),
                          maxZoom: 17,
                        )
                      : null,
                  interactionOptions: const InteractionOptions(
                    flags:
                        InteractiveFlag.all &
                        ~InteractiveFlag.rotate &
                        ~InteractiveFlag.scrollWheelZoom,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/tiles/{z}/{x}/{y}.png',
                    fallbackUrl:
                        'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
                    userAgentPackageName: 'eg.sahaba.admin',
                    maxZoom: 19,
                  ),
                  MarkerLayer(markers: markers),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        '© OpenStreetMap contributors © OSM France',
                      ),
                    ],
                    alignment: AttributionAlignment.bottomLeft,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _legend(Icons.two_wheeler_outlined, kBlueDeep, kCourier),
            _legend(Icons.storefront, kBrand, kStore),
            _legend(Icons.location_on, kDangerDeep, kAuditActorCustomer),
            _legendDot(kAmber, kPickupMoment),
            _legendDot(kViolet, kDeliveryMoment),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              kCourierLocation,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            TextButton(onPressed: _load, child: const Text(kRefresh)),
          ],
        ),
        Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) => _body(j as Map),
        ),
      ],
    );
  }
}
