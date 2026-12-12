import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/zones_repo.dart';
import '../state/zones_cubit.dart';
import 'zone_form.dart';

/// مناطق التشغيل (٩ ديسمبر ٢٠٢٦): شاشة واحدة، مفتاحين.
///
/// المحافظة = المفتاح الكبير. مقفولة ⇒ مفيش توصيل في أى حي جواها.
/// الحي = مفتاح لوحده جوه المحافظة المفتوحة. مقفول ⇒ التوصيل واقف فيه بس.
/// القفل بيمنع التوصيل، والاستلام من الفرع بيفضل شغال، والمتجر بيظهر للعميل
/// مكتوب عليه «استلام بس». الطلبات اللى اتعملت قبل القفل مابتتأثرش.
/// مدى توصيل كل متجر ورسومه زي ما هم بالظبط — الشاشة دي مابتلمسهمش.
///
/// الويدجت بيرسم ZonesState بس، والنداءات كلها فى ZonesCubit.
class ZonesPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final ZonesRepo? repo;
  const ZonesPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ZonesCubit(repo: repo),
    child: const _ZonesView(),
  );
}

class _ZonesView extends StatelessWidget {
  const _ZonesView();

  Future<void> _openPolygon(BuildContext context, Map<String, dynamic> area) async {
    final cubit = context.read<ZonesCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ZoneForm(zone: area, repo: cubit.repo),
    );
    if (ok == true) cubit.reload();
  }

  Future<void> _toggleGov(BuildContext context, Map<String, dynamic> g, bool v) async {
    final (msg, isError) = await context.read<ZonesCubit>().setGovernorateOpen(g, v);
    if (!context.mounted || msg.isEmpty) return;
    toast(context, msg, error: isError);
  }

  Future<void> _toggleArea(BuildContext context, Map<String, dynamic> a, bool v) async {
    final (msg, isError) = await context.read<ZonesCubit>().setAreaOpen(a, v);
    if (!context.mounted || msg.isEmpty) return;
    toast(context, msg, error: isError);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ZonesCubit>();
    return PullToRefresh(
      onRefresh: () async => cubit.reload(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(kNavZones, actions: [
          IconButton(onPressed: cubit.reload, icon: const Icon(Icons.refresh), tooltip: kRefresh),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: cubit.state.future,
            onRetry: cubit.load,
            builder: (list) {
              if (list.isEmpty) return emptyPage(kCoverageNoGovernorates);
              return ListView(padding: pagePad(context), children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(kCoverageTip, style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
                ),
                for (final g in list) _GovernorateCard(
                  g: g,
                  onToggleGov: (v) => _toggleGov(context, g, v),
                  onToggleArea: (a, v) => _toggleArea(context, a, v),
                  onEditPolygon: (a) => _openPolygon(context, a),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

/// الحي ليه مضلع؟ عقد الـAPI (باتش التغطية) بيرجّع `no_polygon` بوليان،
/// ولو مش موجود بنحسبها من طول الـpolygon (اللي GET /admin/coverage بيرجّعه دلوقت).
bool _areaHasPolygon(Map<String, dynamic> a) {
  final flag = a['no_polygon'];
  if (flag is bool) return !flag;
  return ((a['polygon'] as List?) ?? const []).isNotEmpty;
}

int? _intOrNull(Object? v) => v is num ? v.toInt() : null;

/// كارت المحافظة: المفتاح الكبير فوق، وتحته أحياؤها بمفاتيحها.
class _GovernorateCard extends StatelessWidget {
  final Map<String, dynamic> g;
  final ValueChanged<bool> onToggleGov;
  final void Function(Map<String, dynamic> area, bool v) onToggleArea;
  final void Function(Map<String, dynamic> area) onEditPolygon;
  const _GovernorateCard({required this.g, required this.onToggleGov, required this.onToggleArea, required this.onEditPolygon});

  @override
  Widget build(BuildContext context) {
    final open = g['governorate_open'] == true;
    final areas = ((g['areas'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final visible = (g['stores_visible'] as num?)?.toInt() ?? 0;
    final total = (g['stores_total'] as num?)?.toInt() ?? 0;
    // ملخص المحافظة: بنفضّل حقول السيرفر لو موجودة، وإلا بنحسبها من الأحياء.
    final apiNoPolygon = _intOrNull(g['areas_without_polygon']);
    final apiClosed = _intOrNull(g['areas_closed']);
    final apiReady = g['delivery_ready'] is bool ? g['delivery_ready'] as bool : null;
    final noPolygon = apiNoPolygon ?? areas.where((a) => !_areaHasPolygon(a)).length;
    final closed = apiClosed ?? areas.where((a) => a['is_open'] != true).length;
    final ready = apiReady ?? (open && areas.any((a) => a['is_open'] == true && _areaHasPolygon(a)));
    final summaryDerived = apiNoPolygon == null || apiClosed == null || apiReady == null;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(open ? Icons.check_circle : Icons.lock_outline, color: open ? kBrand : kInkMuted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${g['governorate_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: AppText.sizeMd)),
                Text(
                  '$visible / $total $kCoverageStores',
                  style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
                ),
              ]),
            ),
            Text(open ? kZoneOpenLabel : kZoneClosedLabel, style: TextStyle(fontWeight: FontWeight.bold, color: open ? kBrand : kInkMuted)),
            const SizedBox(width: AppSpacing.sm),
            Switch(value: open, onChanged: onToggleGov),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              '$kCoverageAreasNoPolygon: $noPolygon  •  $kCoverageAreasClosed: $closed  •  '
              '${ready ? kCoverageReadyYes : kCoverageReadyNo}'
              '${summaryDerived ? ' ($kCoverageDerivedNote)' : ''}',
              style: TextStyle(
                fontSize: AppText.sizeXs,
                height: 1.45,
                color: (noPolygon > 0 || closed > 0 || !ready) ? kWarn : kInkSoft,
              ),
            ),
          ),
          if (!open)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(kCoverageGovClosedHint, style: const TextStyle(fontSize: AppText.sizeXs, color: kInkMuted, height: 1.5)),
            ),
          const Divider(height: AppSpacing.lg),
          if (areas.isEmpty)
            Text(kCoverageNoAreas, style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft))
          else
            for (final a in areas)
              Builder(builder: (_) {
                final areaOpen = a['is_open'] == true;
                // الحي مش شغال دلوقت لو المحافظة مقفولة، حتى لو مفتاحه هو مفتوح:
                // الحالة الداخلية محفوظة، بس العرض بيوضّح إنها واقفة مع المحافظة.
                final running = open && areaOpen;
                final corners = ((a['polygon'] as List?) ?? const []).length;
                final hasPolygon = _areaHasPolygon(a);
                final stateText = !open
                    ? kCoverageAreaGovClosed
                    : (areaOpen ? kZoneOpenLabel : kZoneClosedLabel);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: ResTile(
                    leading: Icon(Icons.map_outlined, color: running ? kBrand : kInkMuted),
                    title: Text('${a['name_ar'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text([
                        '$corners $kZoneCorners',
                        stateText,
                        if (!areaOpen) kCoveragePickupOnly,
                      ].join('  •  ')),
                      // الحي من غير مضلع مش بيدخل التغطية أصلًا — التحذير هنا عشان
                      // «0 كورنر» لوحدها كانت بتعدي كأنها معلومة عادية.
                      if (!hasPolygon)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(kCoverageNoPolygon,
                              style: const TextStyle(fontSize: AppText.sizeXs, color: kWarn, height: 1.4)),
                        ),
                    ]),
                    actions: [
                      // مقفولة مع المحافظة ⇒ المفتاح باهت ومش بيتضغط.
                      Opacity(
                        opacity: open ? 1 : 0.45,
                        child: Switch(
                          value: areaOpen,
                          onChanged: open ? (v) => onToggleArea(a, v) : null,
                        ),
                      ),
                      IconButton(onPressed: () => onEditPolygon(a), icon: const Icon(Icons.edit_outlined), tooltip: kCoverageEditPolygon),
                    ],
                  ),
                );
              }),
        ]),
      ),
    );
  }
}
