import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/config.dart';
import '../../../core/core.dart';
import '../domain/zones_repo.dart';
import '../state/zone_form_cubit.dart';

/// فورم المنطقة: اسم + كورنرز على الخريطة (اضغط تحط كورنر) + مفتوحة/مقفولة.
/// الويدجت بيرسم ZoneFormState بس؛ الكورنرز والتحقق والحفظ فى ZoneFormCubit.
class ZoneForm extends StatelessWidget {
  /// null = منطقة جديدة.
  final Map<String, dynamic>? zone;
  final ZonesRepo? repo;
  const ZoneForm({super.key, this.zone, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ZoneFormCubit(zoneId: zone == null ? null : '${zone!['id']}', zone: zone, repo: repo),
    child: _ZoneFormView(zone: zone),
  );
}

class _ZoneFormView extends StatefulWidget {
  final Map<String, dynamic>? zone;
  const _ZoneFormView({this.zone});

  @override
  State<_ZoneFormView> createState() => _ZoneFormViewState();
}

class _ZoneFormViewState extends State<_ZoneFormView> {
  /// الكونترولر بيفضل فى الويدجت زى باقى الشاشات.
  final _name = TextEditingController();

  /// بنحتاجه عشان سحب الكورنر يحوّل حركة الإصبع من بكسل لـlat/lng.
  final _map = MapController();

  @override
  void initState() {
    super.initState();
    _name.text = '${widget.zone?['name_ar'] ?? ''}';
  }

  @override
  void dispose() {
    _name.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final res = await context.read<ZoneFormCubit>().save(_name.text);
    if (res == null || !mounted) return;
    final (msg, isError) = res;
    if (isError) {
      toast(context, msg, error: true);
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ZoneFormCubit>().state;
    final cubit = context.read<ZoneFormCubit>();
    final narrow = isNarrow(context);
    final pts = st.points;
    return FormDialog(
title: widget.zone == null ? kZoneNew : kZoneEdit,
width: narrow ? MediaQuery.of(context).size.width : AppSizes.canvas,
scroll: true,
cancelLabel: kAuditActionCancel,
confirmLabel: kSave,
onConfirm: _save,
busy: st.busy,
child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: _name,
              maxLength: 60,
              decoration: const InputDecoration(labelText: kZoneName, counterText: ''),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(kZoneTapHint, style: TextStyle(fontSize: AppText.sizeXs, height: 1.45, color: kInkSoft)),
            Text(kZoneDragHint, style: TextStyle(fontSize: AppText.sizeXs, height: 1.45, color: kInkSoft)),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: SizedBox(
                height: 340,
                child: FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: pts.isNotEmpty ? pts.first : const LatLng(31.2188, 29.9411),
                    initialZoom: pts.isNotEmpty ? 11 : 10,
                    // بدون doubleTapZoom: الأدمن بيحط الكورنرز بضغطات ورا بعض، والزووم
                    // بالضغطتين كان بيبلع الكورنر التالت لو اتحط بسرعة.
                    // عجلة الماوس بتزوّم تانى (طلب الأدمن). الضغطتين لسه مقفولة عشان
                    // الكورنرز اللى بتتحط ورا بعض بسرعة متتبلعش.
                    interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all &
                            ~InteractiveFlag.rotate &
                            ~InteractiveFlag.doubleTapZoom),
                    onTap: (_, p) => cubit.addPoint(p),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: '$tilesBase/{z}/{x}/{y}.png',
                      fallbackUrl: 'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
                      userAgentPackageName: 'eg.sahaba.admin',
                      maxZoom: 19,
                    ),
                    if (pts.length >= 3)
                      PolygonLayer(polygons: [
                        Polygon(
                            points: pts,
                            color: kBrand.withValues(alpha: 0.18),
                            borderColor: kBrand,
                            borderStrokeWidth: 2),
                      ])
                    else if (pts.length == 2)
                      PolylineLayer(polylines: [Polyline(points: pts, strokeWidth: 2, color: kBrand)]),
                    MarkerLayer(markers: [
                      for (var i = 0; i < pts.length; i++)
                        Marker(
                          point: pts[i],
                          width: 34,
                          height: 34,
                          // السحب بيحرّك الكورنر نفسه؛ الضغط على الخريطة لسه بيضيف كورنر جديد.
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanUpdate: (d) {
                              final cam = _map.camera;
                              final moved = cam.latLngToScreenOffset(pts[i]) + d.delta;
                              cubit.movePoint(i, cam.screenOffsetToLatLng(moved));
                            },
                            child: Center(
                              child: Container(
                                width: 26,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: kBrand,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: kWhite, width: 2)),
                                child: Text('${i + 1}',
                                    style: const TextStyle(color: kWhite, fontSize: AppText.sizeXxs, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Text('${pts.length} $kZoneCorners', style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton(
                onPressed: pts.isEmpty ? null : cubit.undo,
                child: const Text(kZoneUndo),
              ),
              TextButton(
                onPressed: pts.isEmpty ? null : cubit.clear,
                child: const Text(kZoneClearAll),
              ),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: st.open,
              onChanged: cubit.setOpen,
              title: Text(st.open ? kZoneOpenLabel : kZoneClosedLabel),
              subtitle: Text(kZoneSwitchHint, style: const TextStyle(fontSize: AppText.sizeXs, height: 1.4)),
            ),
            // الحي من غير مضلع مش بيدخل التغطية، فالمفتاح لوحده مش كفاية — بنقولها
            // في الفورم قبل الحفظ بدل ما الأدمن يفتحه ويسأل ليه التوصيل لسه مقفول.
            if (pts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(kZoneNoPolygonWarn,
                    style: const TextStyle(fontSize: AppText.sizeXs, color: kWarn, height: 1.45)),
              ),
          ]));
  }
}
