import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/courier_location_repo.dart';
import '../state/courier_location_cubit.dart';
import 'location_dialog.dart';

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
class CourierLocationPanel extends StatelessWidget {
  final String orderId;

  /// بيتبدّل بـfake فى الاختبارات.
  final CourierLocationRepo? repo;
  const CourierLocationPanel(this.orderId, {super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CourierLocationCubit(orderId, repo: repo),
    child: const _CourierLocationView(),
  );
}

class _CourierLocationView extends StatelessWidget {
  const _CourierLocationView();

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
      const SizedBox(width: AppSpacing.xs),
      Text(t, style: const TextStyle(fontSize: AppText.sizeXs)),
    ],
  );

  Widget _legend(IconData i, Color c, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(i, size: 16, color: c),
      const SizedBox(width: AppSpacing.xs),
      Text(t, style: const TextStyle(fontSize: AppText.sizeXs)),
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
      'at_store' => (kWaitingAtStore, kSuccess),
      'at_customer' => (kWaitingAtCustomer, kSuccess),
      'on_the_way' => (kOutForDelivery, kInfoBlue),
      _ => (kNoCourierLocationYet, kInkMuted),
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
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(AppRadius.xl),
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
        const SizedBox(height: AppSpacing.sm),
        Text(
          'المسافة من المتجر: ${_dist(j['distance_store_m'])}   •   من العميل: ${_dist(j['distance_customer_m'])}',
        ),
        Text(
          courier['at'] == null
              ? kNoLocationRecorded
              : 'آخر تحديث: ${dt(courier['at'])}${stale ? kStaleLocationSuffix : ''}',
          style: TextStyle(
            fontSize: AppText.sizeXs,
            color: stale ? kAmberInk : kInkSoft,
          ),
        ),
        if (pick != null)
          Text(
            'مكانه لحظة الاستلام: ${dt(j['pickup']['at'])}',
            style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
          ),
        if (deliv != null)
          Text(
            'مكانه لحظة التسليم: ${dt(j['delivery']['at'])}',
            style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
          ),
        const SizedBox(height: AppSpacing.md),
        if (pts.isEmpty)
          const SizedBox(
            height: AppSizes.chartSm,
            child: Center(child: Text(kNoCoordinates)),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              height: AppSizes.map,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: pts.first,
                  initialZoom: 15,
                  initialCameraFit: pts.length > 1
                      ? CameraFit.coordinates(
                          coordinates: pts,
                          padding: const EdgeInsets.all(AppSpacing.huge),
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
        const SizedBox(height: AppSpacing.sm),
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
    final cubit = context.read<CourierLocationCubit>();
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
            TextButton(onPressed: cubit.load, child: const Text(kRefresh)),
          ],
        ),
        BlocBuilder<CourierLocationCubit, CourierLocationState>(
          builder: (context, st) => Loader<dynamic>(
            future: st.data,
            onRetry: cubit.load,
            builder: (j) => _body(j as Map),
          ),
        ),
      ],
    );
  }
}
