import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/zones_repo.dart';
import '../state/zones_cubit.dart';
import 'zone_form.dart';

/// مناطق التشغيل (٧ ديسمبر ٢٠٢٦): تغطية سحابة نفسها، مش تغطية متجر.
/// المنطقة مضلع بيرسمه الأدمن بكورنرز على الخريطة. العميل جوه أي منطقة مفتوحة بيطلب عادي،
/// وبره كل المناطق المفتوحة بيشوف رسالة إننا مش بنوصّل منطقته لسه، والسيرفر بيرفض الطلب والاقتباس.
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

  Future<void> _openForm(BuildContext context, Map<String, dynamic>? zone) async {
    final cubit = context.read<ZonesCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ZoneForm(zone: zone, repo: cubit.repo),
    );
    if (ok == true) cubit.reload();
  }

  Future<void> _toggle(BuildContext context, Map<String, dynamic> z, bool v) async {
    final (msg, isError) = await context.read<ZonesCubit>().setOpen(z, v);
    if (!context.mounted || msg.isEmpty) return;
    toast(context, msg, error: isError);
  }

  Future<void> _delete(BuildContext context, Map<String, dynamic> z) async {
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
    if (ok != true || !context.mounted) return;
    final (msg, isError) = await context.read<ZonesCubit>().remove(z);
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
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(onPressed: () => _openForm(context, null), icon: const Icon(Icons.add_location_alt_outlined), label: const Text(kZoneNew)),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: cubit.state.future,
            onRetry: cubit.load,
            builder: (list) {
              if (list.isEmpty) return emptyPage(kZonesEmpty);
              return ListView(padding: pagePad(context), children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(kZonesTip, style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
                ),
                for (final z in list)
                  Card(
                    child: ResTile(
                      leading: Icon(Icons.map_outlined, color: z['is_open'] == true ? kBrand : kInkMuted),
                      title: Text('${z['name_ar'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text([
                        '${((z['polygon'] as List?) ?? const []).length} $kZoneCorners',
                        if (z['is_open'] == true) kZoneOpenLabel else kZoneClosedLabel,
                      ].join('  •  ')),
                      actions: [
                        Switch(value: z['is_open'] == true, onChanged: (v) => _toggle(context, z, v)),
                        IconButton(onPressed: () => _openForm(context, z), icon: const Icon(Icons.edit_outlined), tooltip: kEdit),
                        IconButton(onPressed: () => _delete(context, z), icon: const Icon(Icons.delete_outline), tooltip: kClear),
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
