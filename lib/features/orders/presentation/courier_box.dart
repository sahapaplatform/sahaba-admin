import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../couriers/presentation/courier_location.dart';
import '../../../core/theme/app_colors.dart';

/// مندوب الطلب (للتوصيل بسحابة بس): إسناد / نقل لمندوب تاني / سحب. مقفول بعد استلام الطلب من المتجر.
class CourierBox extends StatefulWidget {
  final String orderId;
  final String status;
  const CourierBox(this.orderId, this.status);
  @override
  State<CourierBox> createState() => _CourierBoxState();
}

class _CourierBoxState extends State<CourierBox> {
  late Future<dynamic> _f = Api.i.get('orders/${widget.orderId}/courier-info');
  bool _busy = false;
  // كل حاجة بتتعمل جوه نفس نافذة الطلب: مفيش نافذة فوق نافذة.
  List<Map<String, dynamic>>? _picker;
  String? _pick;
  bool _confirmRemove = false;
  bool _showMap = false;
  bool _confirmCodes = false;
  Map<String, dynamic>? _newCodes;

  void _reload() => setState(() => _f = Api.i.get('orders/${widget.orderId}/courier-info'));

  Future<void> _run(Future<dynamic> Function() fn, String ok) async {
    setState(() => _busy = true);
    try {
      await fn();
      Api.i.clearCache();
      if (mounted) toast(context, ok);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
      _reload();
    }
  }

  Future<void> _assign(String? currentId) async {
    final j = await Api.i.get('couriers') as Map;
    final list = (j['couriers'] as List)
        .cast<Map<String, dynamic>>()
        .where((k) => k['is_active'] == true && k['current_order_id'] == null && k['id'] != currentId)
        .toList();
    if (!mounted) return;
    if (list.isEmpty) {
      toast(context, kNoFreeCourier, error: true);
      return;
    }
    setState(() {
      _picker = list;
      _pick = null;
      _confirmRemove = false;
    });
  }

  Future<void> _doAssign(String pick) async {
    setState(() => _picker = null);
    await _run(() => Api.i.post('orders/${widget.orderId}/assign', {'courier_id': pick}), kAssignedNotified);
  }

  void _remove() => setState(() {
        _confirmRemove = true;
        _picker = null;
      });

  Future<void> _doRemove() async {
    setState(() => _confirmRemove = false);
    await _run(() => Api.i.post('orders/${widget.orderId}/unassign', {}), kWithdrawnFromCourier);
  }

  Future<void> _doReissue() async {
    setState(() => _confirmCodes = false);
    setState(() => _busy = true);
    try {
      final r = await Api.i.post('orders/${widget.orderId}/reissue-codes', {}) as Map;
      if (mounted) setState(() => _newCodes = r.cast<String, dynamic>());
      if (mounted) toast(context, kNewCodesDone);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: _f,
      builder: (c, snap) {
        final d = snap.data;
        if (d is! Map || d['by_sahaba'] != true) return const SizedBox.shrink();
        final k = d['courier'] as Map?;
        final offer = d['offer'] as Map?;
        final can = d['can_change'] == true;
        final label = k != null
            ? 'المندوب: #${k['number']}  ${k['name']}  •  ${k['phone']}'
            : offer != null
                ? 'معروض على: #${offer['number']}  ${offer['name']} (مستني رده)'
                : kNoCourierAssignedYet;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Divider(height: 24),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (!can && (k != null)) const Padding(padding: EdgeInsets.only(top: 4), child: Text(kOrderDeliveredCannotChangeCourier, style: TextStyle(color: Colors.grey, fontSize: 12.5))),
          if (can || k != null) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (can)
                OutlinedButton(onPressed: _busy ? null : () => _assign(k?['id'] as String?), child: Text(k == null ? kAssignToCourier : kMoveToAnotherCourier)),
              if (can && (k != null || offer != null))
                OutlinedButton(
                    onPressed: _busy ? null : _remove,
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                    child: const Text(kWithdrawFromCourier)),
              if (k != null)
                OutlinedButton.icon(
                    onPressed: () => setState(() => _showMap = !_showMap),
                    icon: const Icon(Icons.place_outlined, size: 18),
                    label: const Text(kCourierLocation)),
              if (d['can_reissue_codes'] == true)
                OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                              _confirmCodes = true;
                              _newCodes = null;
                            }),
                    child: const Text(kNewCodes)),
            ]),
            if (_picker != null) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _pick,
                isExpanded: true,
                decoration: const InputDecoration(labelText: kCourierFreeOnly),
                items: [
                  for (final k in _picker!)
                    DropdownMenuItem(
                        value: '${k['id']}',
                        child: Text('#${k['courier_number']}  ${k['name']}  •  ${k['phone']}  •  ${k['is_available'] == true ? kAvailable : kUnavailable}'))
                ],
                onChanged: (v) => setState(() => _pick = v),
              ),
              const SizedBox(height: 8),
              Row(children: [
                TextButton(onPressed: () => setState(() => _picker = null), child: const Text(kAuditActionCancel)),
                const SizedBox(width: 8),
                FilledButton(
                    onPressed: _pick == null || _busy ? null : () => _doAssign(_pick!),
                    child: const Text(kConfirm)),
              ]),
            ],
            if (_confirmRemove) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: kDangerSoft, borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text(kWithdrawOrderConfirm),
                  const SizedBox(height: 6),
                  Row(children: [
                    TextButton(onPressed: () => setState(() => _confirmRemove = false), child: const Text(kBack)),
                    const SizedBox(width: 8),
                    FilledButton(
                        onPressed: _busy ? null : _doRemove,
                        style: FilledButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text(kWithdraw)),
                  ]),
                ]),
              ),
            ],
            if (_showMap) ...[
              const SizedBox(height: 10),
              CourierLocationPanel(widget.orderId),
            ],
            if (_confirmCodes) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: kWarnSoft, borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text(kRegenerateCodesConfirm),
                  const SizedBox(height: 6),
                  Row(children: [
                    TextButton(onPressed: () => setState(() => _confirmCodes = false), child: const Text(kBack)),
                    const SizedBox(width: 8),
                    FilledButton(onPressed: _busy ? null : _doReissue, child: const Text(kConfirm)),
                  ]),
                ]),
              ),
            ],
            if (_newCodes != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: kSuccessSoft, borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('كود الاستلام للمطعم: ${_newCodes!['pickup_code']}   •   كود التسليم للعميل: ${_newCodes!['delivery_code']}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  TextButton(onPressed: () => setState(() => _newCodes = null), child: const Text(kOk)),
                ]),
              ),
            ],
          ],
        ]);
      },
    );
  }
}
