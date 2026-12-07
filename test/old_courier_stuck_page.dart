// نسخة من شاشة «طلبات محتاجة تدخل» قبل الـrefactor، بتقرا داتا فيك — عشان صورة «قبل».
// التغيير الوحيد: setState(() => x = y) اتحوّل لبلوك (assertion فى الـdebug بس)، والـApi بقى فيك.
import 'package:material_ui/material_ui.dart';

import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_location.dart';

/// شاشة "طلبات محتاجة تدخل": طلبات مناديب محتاجة الأدمن (متعطل، أكواد غلط، مشكلة في المتجر، مرتجع لسه متأكدش).
/// الداتا: GET admin/courier-stuck، POST admin/orders/:id/{reassign|close|reset-attempts}.

final beforeApi = _BeforeApi();

class _BeforeApi {
  Future<dynamic> get(String path) async {
    if (path == 'courier-stuck') return {'orders': kStuckSample};
    return {'couriers': []};
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async => {};
}

const kStuckSample = [
  {'order_id': 'o1', 'order_number': 1042, 'courier_id': 'c1', 'courier_name': 'محمود علي', 'reason': 'fail_request', 'minutes': 25, 'last_location_at': '2026-12-07T09:10:00Z', 'pickup_verified_at': '2026-12-07T09:00:00Z', 'detail': ''},
  {'order_id': 'o2', 'order_number': 1041, 'courier_id': 'c2', 'courier_name': 'كريم حسن', 'reason': 'code_locked', 'minutes': 12, 'last_location_at': null, 'pickup_verified_at': null, 'detail': 'pickup'},
  {'order_id': 'o3', 'order_number': 1039, 'courier_id': null, 'courier_name': null, 'reason': 'max_offers', 'minutes': 40, 'last_location_at': null, 'pickup_verified_at': null, 'detail': '5'},
  {'order_id': 'o4', 'order_number': 1037, 'courier_id': 'c3', 'courier_name': 'ياسر', 'reason': 'store_problem', 'minutes': 8, 'last_location_at': '2026-12-07T09:20:00Z', 'pickup_verified_at': null, 'detail': 'المتجر مقفول'},
];

class OldCourierStuckPage extends StatefulWidget {
  const OldCourierStuckPage({super.key});
  @override
  State<OldCourierStuckPage> createState() => _OldCourierStuckPageState();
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

class _OldCourierStuckPageState extends State<OldCourierStuckPage> {
  Future<dynamic>? _f;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() {
        _f = beforeApi.get('courier-stuck');
      });

  Future<void> _run(Future<void> Function() fn, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
      if (mounted) toast(context, done);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reassign(Map<String, dynamic> o) async {
    final j = await beforeApi.get('couriers') as Map;
    final list = (j['couriers'] as List)
        .cast<Map<String, dynamic>>()
        .where(
          (k) =>
              k['is_active'] == true &&
              k['is_available'] == true &&
              k['current_order_id'] == null &&
              k['id'] != o['courier_id'],
        )
        .toList();
    if (!mounted) return;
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
    await _run(
      () async =>
          beforeApi.post('orders/${o['order_id']}/reassign', {'courier_id': pick}),
      kAssignedToNewCourier,
    );
  }

  Future<void> _close(Map<String, dynamic> o) async {
    if (!await confirmDialog(
      context,
      'قفل الطلب #${o['order_number']}؟ هيتلغي ويتحرر المندوب، ولو لسه ما استلمش بيتحسبله مشوار الاستلام في العهدة. لو المندوب استلم الطلب خلاص، اقفله من مسار الفشل مش من هنا.',
      ok: kCloseOrder,
    )) {
      return;
    }
    await _run(
      () async => beforeApi.post('orders/${o['order_id']}/close', {}),
      kDeactivated,
    );
  }

  Future<void> _failDecision(Map<String, dynamic> o, bool approve) async {
    final ok = await confirmDialog(
      context,
      approve
          ? 'موافقة على فشل الطلب #${o['order_number']}؟ الطلب هيتقفل فاشل ويرجع للتاجر بكود مرتجع، وأجر المندوب هيتحسب بقواعد الفشل الحالية. المندوب هيوصله إشعار بالموافقة.'
          : 'رفض فشل الطلب #${o['order_number']}؟ المندوب هيكمّل التوصيل وهتوصله ملاحظة بالرفض.',
      ok: approve ? kApproveFailure : kReject,
    );
    if (!ok) return;
    await _run(
      () async => beforeApi.post('orders/${o['order_id']}/fail-decision', {
        'approve': approve,
      }),
      approve ? kFailureApproved : kFailureRejected,
    );
  }

  Future<void> _reset(Map<String, dynamic> o) async {
    final d = '${o['detail']}';
    final purpose = d == 'delivery'
        ? 'delivery'
        : d == 'return'
        ? 'return'
        : 'pickup';
    if (!await confirmDialog(
      context,
      'صفّر محاولات الكود للطلب #${o['order_number']}؟ اتأكد بالتليفون الأول إن المندوب عند المتجر أو العميل فعلاً.',
      ok: kReset,
    )) {
      return;
    }
    await _run(
      () async => beforeApi.post('orders/${o['order_id']}/reset-attempts', {
        'purpose': purpose,
      }),
      kAttemptsReset,
    );
  }

  Widget _card(Map<String, dynamic> o) {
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
                    onPressed: _busy ? null : () => _failDecision(o, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                    ),
                    child: const Text(kApproveFailure),
                  ),
                if (reason == 'fail_request')
                  OutlinedButton(
                    onPressed: _busy ? null : () => _failDecision(o, false),
                    child: const Text(kReject),
                  ),
                if (reason == 'code_locked')
                  OutlinedButton(
                    onPressed: _busy ? null : () => _reset(o),
                    child: const Text(kResetAttempts),
                  ),
                if (reason != 'awaiting_return')
                  OutlinedButton(
                    onPressed: _busy ? null : () => _reassign(o),
                    child: const Text(kReassign),
                  ),
                if (o['pickup_verified_at'] == null)
                  OutlinedButton(
                    onPressed: _busy ? null : () => _close(o),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          kNavCourierStuck,
          actions: [
            IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          ],
        ),
        Expanded(
          child: Loader<dynamic>(
            future: _f,
            onRetry: _load,
            builder: (j) {
              final rows = ((j as Map)['orders'] as List)
                  .cast<Map<String, dynamic>>();
              if (rows.isEmpty) return emptyState(kStuckEmpty);
              return ListView(
                padding: pagePad(context, top: 8),
                children: [for (final o in rows) _card(o)],
              );
            },
          ),
        ),
      ],
    );
  }
}
