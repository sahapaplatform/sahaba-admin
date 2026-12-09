import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../couriers/presentation/courier_labels.dart';
import '../../couriers/presentation/courier_location.dart';
import '../../plans/presentation/billing_labels.dart';
import '../domain/courier_box_repo.dart';
import '../state/courier_box_cubit.dart';

/// مندوب الطلب (للتوصيل بسحابة بس): إسناد / نقل لمندوب تاني / سحب. مقفول بعد استلام الطلب من المتجر.
/// الويدجت بيرسم CourierBoxState بس، والنداءات كلها فى CourierBoxCubit.
class CourierBox extends StatelessWidget {
  final String orderId;
  final String status;
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final CourierBoxRepo? repo;
  /// زرار تبديل «مين بيوصّل» — بيتفعّل فى تفاصيل الطلب بس (النسخة القديمة للمقارنة تفضل زي ما هي).
  final bool showDeliveryBySwitch;
  const CourierBox(this.orderId, this.status, {this.repo, this.showDeliveryBySwitch = false, super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => CourierBoxCubit(orderId, repo: repo),
        child: _CourierBoxView(status, showDeliveryBySwitch),
      );
}

class _CourierBoxView extends StatelessWidget {
  const _CourierBoxView(this.status, this.showDeliveryBySwitch);
  final String status;
  final bool showDeliveryBySwitch;

  void _toastResult(BuildContext context, (String, bool)? r) {
    if (r == null || !context.mounted) return;
    toast(context, r.$1, error: r.$2);
  }

  /// صف مندوب في قائمة الإسناد: سطر الحالة (متاح/مشغول + آخر موقع) وزرار «إسناد» بيسند
  /// في نفس الضغطة. قبل كده كان اختيار من dropdown وزرار «تأكيد» مقفول لغاية ما تختار،
  /// فالضغط على «تأكيد» من غير اختيار مكان مبيعملش أي نداء للسيرفر (أوردر #395).
  Widget _pickerRow(BuildContext context, CourierBoxCubit c, CourierBoxState s, Map<String, dynamic> k) {
    final free = k['current_order_id'] == null;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(children: [
        Expanded(
          child: Text(courierPickerLabel(k),
              style: const TextStyle(fontSize: AppText.sizeXs, color: kInkMuted)),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: s.busy || !free
              ? null
              : () async {
                  final r = await c.doAssign('${k['id']}');
                  if (context.mounted) _toastResult(context, r);
                },
          child: const Text(kAssignShort),
        ),
      ]),
    );
  }

  /// تبديل مين بيوصّل: سبب اختياري، والرفض بيطلع برسالة السيرفر العربي لو بعتها.
  Future<void> _switch(BuildContext context, CourierBoxCubit c, String target) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(kDeliveryBySwitchTitle),
        content: SizedBox(
          width: AppSizes.dialog,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const HelpText(kDeliveryBySwitchTip),
            TextField(
              controller: reason,
              decoration: const InputDecoration(labelText: kDeliveryByReasonLabel),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kConfirm)),
        ],
      ),
    );
    if (ok != true) return;
    final r = await c.doDeliveryBy(target, reason: reason.text);
    if (context.mounted) _toastResult(context, r);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<CourierBoxCubit, CourierBoxState>(
        builder: (context, s) {
          final c = context.read<CourierBoxCubit>();
          return FutureBuilder<dynamic>(
            future: s.future,
            builder: (ctx, snap) {
              final d = snap.data;
              if (d is! Map) return const SizedBox.shrink();
              final open = status != 'delivered' && status != 'cancelled';
              // مش توصيل سحابة: مفيش مندوب يتعيّن. السطر اللي بيقول ليه بيتكتب فى تفاصيل الطلب
              // فوق الصندوق ده (kAssignSahabaOnlyTip)، وهنا بنسيب زرار التبديل بس.
              if (d['by_sahaba'] != true) {
                if (!(open && showDeliveryBySwitch)) return const SizedBox.shrink();
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Divider(height: 24),
                  OutlinedButton(
                    onPressed: s.busy ? null : () => _switch(context, c, 'sahaba'),
                    child: const Text(kDeliveryBySwitchToSahaba),
                  ),
                ]);
              }
              final k = d['courier'] as Map?;
              final offer = d['offer'] as Map?;
              final can = d['can_change'] == true;
              // مفيش مندوب: لو السيرفر قال السبب (صف 8118) بنعرضه، ولو آخر إسناد
              // يدوي اترفض بنعرض نص الرفض هنا نفسه بدل «مفيش مندوب» العامة.
              final noReason = courierNoReasonAr['${d['no_courier_reason'] ?? ''}'];
              final none = k == null && offer == null;
              final label = k != null
                  ? 'المندوب: #${k['number']}  ${k['name']}  •  ${k['phone']}'
                  : offer != null
                      ? 'معروض على: #${offer['number']}  ${offer['name']} (مستني رده)'
                      : (none ? (s.assignError ?? kNoCourierAssignedYet) : kNoCourierAssignedYet);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Divider(height: 24),
                Text(label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: none && s.assignError != null ? kDanger : null,
                    )),
                if (none && noReason != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text('السبب: $noReason',
                        style: const TextStyle(fontSize: AppText.sizeXs, color: kInkMuted)),
                  ),
                if (!can && (k != null))
                  const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(kOrderDeliveredCannotChangeCourier, style: TextStyle(color: kInkMuted, fontSize: AppText.sizeXs))),
                if (can || k != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    if (can)
                      OutlinedButton(
                          onPressed: s.busy
                              ? null
                              : () async {
                                  final r = await c.assign(k?['id'] as String?);
                                  if (context.mounted) _toastResult(context, r);
                                },
                          child: Text(k == null ? kAssignToCourier : kMoveToAnotherCourier)),
                    if (can && (k != null || offer != null))
                      OutlinedButton(
                          onPressed: s.busy ? null : c.startRemove,
                          style: OutlinedButton.styleFrom(foregroundColor: kDanger),
                          child: const Text(kWithdrawFromCourier)),
                    if (open && k == null && showDeliveryBySwitch)
                      OutlinedButton(
                          onPressed: s.busy ? null : () => _switch(context, c, 'restaurant'),
                          child: const Text(kDeliveryBySwitchToStore)),
                    if (k != null)
                      OutlinedButton.icon(
                          onPressed: c.toggleMap,
                          icon: const Icon(Icons.place_outlined, size: 18),
                          label: const Text(kCourierLocation)),
                    if (d['can_reissue_codes'] == true)
                      OutlinedButton(onPressed: s.busy ? null : c.startCodes, child: const Text(kNewCodes)),
                  ]),
                  if (s.picker != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Text(kPickCourierHint,
                        style: TextStyle(color: kInkMuted, fontSize: AppText.sizeXs)),
                    for (final k in s.picker!) _pickerRow(context, c, s, k),
                    TextButton(onPressed: c.cancelPicker, child: const Text(kAuditActionCancel)),
                  ],
                  if (s.confirmRemove) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(color: kDangerSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text(kWithdrawOrderConfirm),
                        const SizedBox(height: AppSpacing.sm),
                        Row(children: [
                          TextButton(onPressed: c.cancelRemove, child: const Text(kBack)),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton(
                              onPressed: s.busy
                                  ? null
                                  : () async {
                                      final r = await c.doRemove();
                                      if (context.mounted) _toastResult(context, r);
                                    },
                              style: FilledButton.styleFrom(backgroundColor: kDanger),
                              child: const Text(kWithdraw)),
                        ]),
                      ]),
                    ),
                  ],
                  if (s.showMap) ...[
                    const SizedBox(height: AppSpacing.md),
                    CourierLocationPanel(c.orderId),
                  ],
                  if (s.confirmCodes) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(color: kWarnSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text(kRegenerateCodesConfirm),
                        const SizedBox(height: AppSpacing.sm),
                        Row(children: [
                          TextButton(onPressed: c.cancelCodes, child: const Text(kBack)),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton(
                              onPressed: s.busy
                                  ? null
                                  : () async {
                                      final r = await c.doReissue();
                                      if (context.mounted) _toastResult(context, r);
                                    },
                              child: const Text(kConfirm)),
                        ]),
                      ]),
                    ),
                  ],
                  if (s.newCodes != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(color: kSuccessSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('كود الاستلام للمطعم: ${s.newCodes!['pickup_code']}   •   كود التسليم للعميل: ${s.newCodes!['delivery_code']}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xs),
                        TextButton(onPressed: c.dismissCodes, child: const Text(kOk)),
                      ]),
                    ),
                  ],
                ],
              ]);
            },
          );
        },
      );
}
