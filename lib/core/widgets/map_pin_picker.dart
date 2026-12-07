import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// خريطة بدبوس ثابت في النص: المستخدم بيحرّك الخريطة تحت الدبوس
/// أو بيضغط على مكان عشان الدبوس يروح له. بتنادي [onChanged] بالنقطة الجديدة.
/// البلاطات من OpenStreetMap France (مجانية، من غير مفتاح، بتظهر الأسماء العربية المحلية) —
/// سيرفر OSM العام بيخنق شبكات الموبايل (403)، وCARTO basemaps بقى محتاج مفتاح API.
/// مصدر واحد لكل شاشة محتاجة تحدد نقطة (موقع المتجر دلوقتي).
class MapPinPicker extends StatefulWidget {
  final LatLng point;
  final ValueChanged<LatLng> onChanged;
  final double height;
  const MapPinPicker({super.key, required this.point, required this.onChanged, this.height = 280});
  @override
  State<MapPinPicker> createState() => MapPinPickerState();
}

class MapPinPickerState extends State<MapPinPicker> {
  final _c = MapController();

  /// بتنقل الخريطة (والدبوس) لنقطة جديدة من بره، زي لما الرابط يتحلل.
  void moveTo(LatLng p, {double zoom = 16}) => _c.move(p, zoom);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        height: widget.height,
        child: Stack(alignment: Alignment.center, children: [
          FlutterMap(
            mapController: _c,
            options: MapOptions(
              initialCenter: widget.point,
              initialZoom: 15,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom),
              onPositionChanged: (cam, hasGesture) {
                if (hasGesture) widget.onChanged(cam.center);
              },
              onTap: (_, p) {
                _c.move(p, _c.camera.zoom);
                widget.onChanged(p);
              },
            ),
            children: [
              TileLayer(
                // our own tile proxy (Supabase function `tiles`): the browser never talks to a public tile host,
                // which Egyptian mobile carriers throttle. Direct OSM France is only the automatic fallback.
                urlTemplate: 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/tiles/{z}/{x}/{y}.png',
                fallbackUrl: 'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
                userAgentPackageName: 'eg.sahaba.admin',
                maxZoom: 19,
              ),
              const RichAttributionWidget(
                  attributions: [TextSourceAttribution('© OpenStreetMap contributors © OSM France')],
                  alignment: AttributionAlignment.bottomLeft),
            ],
          ),
          // الدبوس ثابت في النص (طرفه السفلي هو النقطة)
          const IgnorePointer(
              child: Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.xxl),
                  child: Icon(Icons.location_on, size: 46, color: kBrand))),
        ]),
      ),
    );
  }
}
