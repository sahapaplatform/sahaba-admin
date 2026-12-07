import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../ads/domain/ads_requests_repo.dart';
import '../../ads/presentation/ads_request_card.dart';
import '../../ads/presentation/fund_prompt.dart';
import '../../ads/state/ads_requests_cubit.dart';
import '../domain/courier_stuck_repo.dart';
import '../state/courier_stuck_cubit.dart';
import 'courier_location.dart';

/// شاشة "طلبات محتاجة تدخل": طلبات مناديب محتاجة الأدمن (متعطل، أكواد غلط، مشكلة في المتجر، مرتجع لسه متأكدش).
/// الداتا: GET admin/courier-stuck، POST admin/orders/:id/{reassign|close|reset-attempts}.
/// وكمان طلبات الإعلانات المستنية (GET admin/ads/campaigns?status=pending) —
/// الطلب كان بيقعد من غير ما حد يشوفه غير لما الأدمن يفتح تبويب الإعلانات بنفسه.
class CourierStuckPage extends StatelessWidget {
  /// بيتبدّل بـfake فى الاختبارات.
  final CourierStuckRepo? repo;
  final AdsRequestsRepo? adsRepo;

  /// فتح شاشة الإعلانات — جاية من الشل (بيتنفّذ وقت الضغط، مش وقت البناء).
  final void Function()? onOpenAds;
  const CourierStuckPage({
    super.key,
    this.repo,
    this.adsRepo,
    this.onOpenAds,
  });

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => CourierStuckCubit(repo: repo)),
      BlocProvider(create: (_) => AdsRequestsCubit(repo: adsRepo)),
    ],
    child: _CourierStuckView(onOpenAds: onOpenAds),
  );
}

const _reasonAr = {
  'fail_request': kFailedOrderCustomerRefused,
  'no_arrival': kStuckCourierLate,
  'code_locked': kOrderClosedWrongCodes,
  'store_problem': kStoreIssueReported,
  'awaiting_return': kFailedOrderAwaitingReturn,
  'no_courier': kNoCourierTookOrder,
  'max_offers': kOrderNoCourierTookIt,
  'no_eligible': kAllCouriersRejected,
};

class _CourierStuckView extends StatelessWidget {
  final void Function()? onOpenAds;
  const _CourierStuckView({this.onOpenAds});

  void _toastRes(BuildContext context, (String, bool)? r) {
    if (r != null && context.mounted) toast(context, r.$1, error: r.$2);
  }

  Future<void> _reassign(BuildContext context, Map<String, dynamic> o) async {
    final cubit = context.read<CourierStuckCubit>();
    final List<Map<String, dynamic>> list;
    try {
      list = await cubit.availableCouriers(o);
    } catch (e) {
      if (context.mounted) toast(context, errText(e), error: true);
      return;
    }
    if (!context.mounted) return;
    if (list.isEmpty) {
      toast(context, kNoCourierAvailable, error: true);
      return;
    }
    String? pick;
    final ok = await showDialogChecked(
      () => pick == null ? kPickCourier : null,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text('إعادة إسناد الطلب #${o['order_number']}'),
          content: SizedBox(
            width: 380,
            child: DropdownButtonFormField<String>(
              initialValue: pick,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: kCourierAvailableOnly,
              ),
              items: [
                for (final k in list)
                  DropdownMenuItem(
                    value: '${k['id']}',
                    child: Text(
                      '#${k['courier_number']}  ${k['name']}  •  ${k['phone']}',
                    ),
                  ),
              ],
              onChanged: (v) => set(() => pick = v),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(kAuditActionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(kAssign),
            ),
          ],
        ),
      ),
    );
    if (ok != true || pick == null) return;
    final r = await cubit.reassign(o, pick!);
    if (context.mounted) _toastRes(context, r);
  }

  Future<void> _close(BuildContext context, Map<String, dynamic> o) async {
    final cubit = context.read<CourierStuckCubit>();
    if (!await confirmDialog(
      context,
      'قفل الطلب #${o['order_number']}؟ هيتلغي ويتحرر المندوب، ولو لسه ما استلمش بيتحسبله مشوار الاستلام في العهدة. لو المندوب استلم الطلب خلاص، اقفله من مسار الفشل مش من هنا.',
      ok: kCloseOrder,
    ))
      return;
    final r = await cubit.closeOrder(o);
    if (context.mounted) _toastRes(context, r);
  }

  Future<void> _failDecision(
    BuildContext context,
    Map<String, dynamic> o,
    bool approve,
  ) async {
    final cubit = context.read<CourierStuckCubit>();
    final ok = await confirmDialog(
      context,
      approve
          ? 'موافقة على فشل الطلب #${o['order_number']}؟ الطلب هيتقفل فاشل ويرجع للتاجر بكود مرتجع، وأجر المندوب هيتحسب بقواعد الفشل الحالية. المندوب هيوصله إشعار بالموافقة.'
          : 'رفض فشل الطلب #${o['order_number']}؟ المندوب هيكمّل التوصيل وهتوصله ملاحظة بالرفض.',
      ok: approve ? kApproveFailure : kReject,
    );
    if (!ok) return;
    final r = await cubit.failDecision(o, approve);
    if (context.mounted) _toastRes(context, r);
  }

  Future<void> _reset(BuildContext context, Map<String, dynamic> o) async {
    final cubit = context.read<CourierStuckCubit>();
    if (!await confirmDialog(
      context,
      'صفّر محاولات الكود للطلب #${o['order_number']}؟ اتأكد بالتليفون الأول إن المندوب عند المتجر أو العميل فعلاً.',
      ok: kReset,
    ))
      return;
    final r = await cubit.resetAttempts(o);
    if (context.mounted) _toastRes(context, r);
  }

  Future<void> _approveAd(BuildContext context, Map<String, dynamic> c) async {
    final cubit = context.read<AdsRequestsCubit>();
    final total = numOf(c['total_amount']);
    final remaining = c['campaign_balance'] == null
        ? total
        : numOf(c['campaign_balance']);
    final p = await promptFunding(
      context,
      total: total,
      remaining: remaining,
    );
    if (p == null || !context.mounted) return;
    final r = await cubit.approve(
      c,
      amount: p.amount,
      ref: p.ref,
      paidOn: p.paidOn,
    );
    if (context.mounted && r != null) toast(context, r.$1, error: r.$2);
  }

  Future<void> _rejectAd(BuildContext context, Map<String, dynamic> c) async {
    final cubit = context.read<AdsRequestsCubit>();
    if (!await confirmDialog(
      context,
      kAdsRequestRejectConfirm,
      ok: kAdsRequestReject,
    ))
      return;
    final r = await cubit.reject(c);
    if (context.mounted && r != null) toast(context, r.$1, error: r.$2);
  }

  Widget _card(BuildContext context, Map<String, dynamic> o, bool busy) {
    final reason = '${o['reason']}';
    final mins = numOf(o['minutes']).toInt();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'طلب #${o['order_number']}  •  ${o['courier_name'] ?? kNoCourierYet}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _reasonAr[reason] ?? reason,
              style: TextStyle(
                color: Colors.orange.shade800,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (reason == 'store_problem' && '${o['detail'] ?? ''}'.isNotEmpty)
              Text('الملاحظة: ${o['detail']}'),
            if (reason == 'max_offers' && '${o['detail'] ?? ''}'.isNotEmpty)
              Text('عدد العروض: ${o['detail']}'),
            Text(
              'بقاله $mins دقيقة   •   آخر موقع للمندوب: ${o['last_location_at'] == null ? kNone : dt(o['last_location_at'])}',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (o['courier_id'] != null)
                  OutlinedButton.icon(
                    onPressed: () =>
                        showCourierLocation(context, '${o['order_id']}'),
                    icon: const Icon(Icons.place_outlined, size: 18),
                    label: const Text(kCourierLocation),
                  ),
                if (reason == 'fail_request')
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () => _failDecision(context, o, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                    ),
                    child: const Text(kApproveFailure),
                  ),
                if (reason == 'fail_request')
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => _failDecision(context, o, false),
                    child: const Text(kReject),
                  ),
                if (reason == 'code_locked')
                  OutlinedButton(
                    onPressed: busy ? null : () => _reset(context, o),
                    child: const Text(kResetAttempts),
                  ),
                if (reason != 'awaiting_return')
                  OutlinedButton(
                    onPressed: busy ? null : () => _reassign(context, o),
                    child: const Text(kReassign),
                  ),
                if (o['pickup_verified_at'] == null)
                  OutlinedButton(
                    onPressed: busy ? null : () => _close(context, o),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                    ),
                    child: const Text(kCloseOrder),
                  ),
              ],
            ),
            if (o['pickup_verified_at'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  kCourierDeliveredCannotClose,
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CourierStuckCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          kNavCourierStuck,
          actions: [
            IconButton(onPressed: cubit.load, icon: const Icon(Icons.refresh)),
          ],
        ),
        Expanded(
          child: BlocBuilder<CourierStuckCubit, CourierStuckState>(
            builder: (context, st) => Loader<dynamic>(
              future: st.orders,
              onRetry: cubit.load,
              builder: (j) {
                final rows = ((j as Map)['orders'] as List)
                    .cast<Map<String, dynamic>>();
                return ListView(
                  padding: pagePad(context, top: 8),
                  children: [
                    _AdsRequestsSection(onOpenAds: onOpenAds),
                    for (final o in rows) _card(context, o, st.busy),
                    if (rows.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: emptyState(kStuckEmpty),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// طلبات الإعلانات فوق كروت المناديب، بنفس شكل باقى الشاشة، وفوقها بحث
/// باسم المتجر أو رقمه — الأدمن مش لازم يلف على كل المتاجر.
class _AdsRequestsSection extends StatefulWidget {
  final void Function()? onOpenAds;
  const _AdsRequestsSection({this.onOpenAds});

  @override
  State<_AdsRequestsSection> createState() => _AdsRequestsSectionState();
}

class _AdsRequestsSectionState extends State<_AdsRequestsSection> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _approveAd(BuildContext context, Map<String, dynamic> c) async {
    final cubit = context.read<AdsRequestsCubit>();
    final total = numOf(c['total_amount']);
    final remaining = c['campaign_balance'] == null
        ? total
        : numOf(c['campaign_balance']);
    final p = await promptFunding(context, total: total, remaining: remaining);
    if (p == null || !context.mounted) return;
    final r = await cubit.approve(
      c,
      amount: p.amount,
      ref: p.ref,
      paidOn: p.paidOn,
    );
    if (context.mounted && r != null) toast(context, r.$1, error: r.$2);
  }

  Future<void> _rejectAd(BuildContext context, Map<String, dynamic> c) async {
    final cubit = context.read<AdsRequestsCubit>();
    if (!await confirmDialog(
      context,
      kAdsRequestRejectConfirm,
      ok: kAdsRequestReject,
    ))
      return;
    final r = await cubit.reject(c);
    if (context.mounted && r != null) toast(context, r.$1, error: r.$2);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdsRequestsCubit>();
    return BlocBuilder<AdsRequestsCubit, AdsRequestsState>(
      builder: (context, st) => FutureBuilder<List<Map<String, dynamic>>>(
        future: st.requests,
        builder: (context, snap) {
          if (snap.hasError) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                errText(snap.error ?? ''),
                style: TextStyle(color: Colors.red.shade700),
              ),
            );
          }
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox.shrink();
          }
          final all = snap.data ?? const <Map<String, dynamic>>[];
          if (all.isEmpty) return const SizedBox.shrink();
          final rows = st.filter(all);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  '${kAdsRequestsTitle} (${all.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              TextField(
                controller: _q,
                onChanged: cubit.setQuery,
                decoration: const InputDecoration(
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 20),
                  hintText: kAdsRequestSearchHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    kAdsRequestNoMatch,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              for (final c in rows)
                AdsRequestCard(
                  campaign: c,
                  busy: st.busyId == '${c['id']}',
                  onApprove: () => _approveAd(context, c),
                  onReject: () => _rejectAd(context, c),
                  onOpen: widget.onOpenAds,
                ),
              const Divider(height: 22),
            ],
          );
        },
      ),
    );
  }
}
