import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import 'package:url_launcher/url_launcher.dart';
import 'blocked_phones.dart';
import '../../couriers/presentation/courier_location.dart';
import '../../../core/theme/app_colors.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Map<String, dynamic>> _rs = [];
  Future<List<Map<String, dynamic>>>? _f;
  String? _rid;
  String? _status;
  Timer? _t;
  // first page only; "عرض المزيد" asks for 50 more (smaller, faster loads and 30s refreshes)
  int _limit = 50;

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (mounted) setState(() => _rs = r);
    }).catchError((_) {});
    _load();
    _t = Timer.periodic(const Duration(seconds: 30), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _load({bool silent = false}) {
    final f = Api.i.list('orders', query: {
      'limit': '$_limit',
      if (_rid != null) 'restaurant_id': _rid!,
      if (_status != null) 'status': _status!,
    });
    if (silent) {
      f.then((v) {
        if (mounted) setState(() => _f = Future.value(v));
      }).catchError((_) {});
    } else {
      setState(() => _f = f);
    }
  }

  String _rname(String? id) {
    for (final r in _rs) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  Future<void> _open(Map<String, dynamic> o) async {
    final r = await showDialog<dynamic>(context: context, builder: (_) => _OrderDialog(o));
    // modal واحد في المرة: الطلب بيتقفل الأول، وبعدين نسأل عن سبب الإلغاء
    if (r == 'cancel-request') {
      if (!mounted) return;
      await _cancelWithReason(o);
    } else if (r == true) {
      _load();
    }
  }

  Future<void> _cancelWithReason(Map<String, dynamic> o) async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: TextField(controller: ctl, decoration: const InputDecoration(labelText: 'سبب الإلغاء (اختياري)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('رجوع')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إلغاء الطلب')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.i.setOrderStatus(o['id'] as String, 'cancelled', reason: ctl.text);
      if (mounted) toast(context, 'اتلغى الطلب');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
    _load();
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('الطلبات', actions: [
        IconButton(
            onPressed: () => showDialog(
                context: context, builder: (_) => BlockedPhonesDialog(restaurants: _rs, restaurantId: _rid)),
            icon: const Icon(Icons.block),
            tooltip: blockedPhonesTitle),
        IconButton(onPressed: () => _load(), icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
      ]),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          RestaurantPicker(
              restaurants: _rs,
              value: _rid,
              onChanged: (v) {
                _rid = v;
                _load();
              }),
          SizedBox(
            width: 200,
            child: DropdownButtonFormField<String?>(
              initialValue: _status,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'الحالة', isDense: true, border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('كل الحالات')),
                for (final s in orderStatuses) DropdownMenuItem<String?>(value: s, child: Text(statusAr[s]!)),
              ],
              onChanged: (v) {
                _status = v;
                _load();
              },
            ),
          ),
        ]),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (os) {
            if (os.isEmpty) return emptyPage('مفيش طلبات');
            return ListView.separated(
              padding: pagePad(context),
              itemCount: os.length + (os.length >= _limit ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (c, i) {
                if (i == os.length) {
                  return Center(
                      child: OutlinedButton(
                          onPressed: () {
                            _limit += 50;
                            _load();
                          },
                          child: const Text('عرض المزيد')));
                }
                final o = os[i];
                return Card(
                  child: ListTile(
                    onTap: () => _open(o),
                    title: Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text('#${o['order_number']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${o['customer_name'] ?? ''}'),
                      StatusChip('${o['status']}'),
                    ]),
                    subtitle: Text([
                      _rname(o['restaurant_id'] as String?),
                      dt(o['created_at']),
                      o['order_type'] == 'delivery' ? 'توصيل' : 'استلام',
                      payMethodAr['${o['payment_method']}'] ?? '${o['payment_method']}',
                    ].where((e) => e.isNotEmpty).join('  •  ')),
                    trailing: Text(money(o['total']), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                );
              },
            );
          },
        ),
      ),
    ]),
    );
  }
}

class _OrderDialog extends StatefulWidget {
  final Map<String, dynamic> o;
  const _OrderDialog(this.o);
  @override
  State<_OrderDialog> createState() => _OrderDialogState();
}

class _OrderDialogState extends State<_OrderDialog> {
  bool _busy = false;

  Future<void> _set(String s) async {
    // الإلغاء محتاج سبب: بنقفل الطلب ونسأل في الصفحة، مش dialog فوق dialog
    if (s == 'cancelled') {
      Navigator.pop(context, 'cancel-request');
      return;
    }
    setState(() => _busy = true);
    try {
      await Api.i.setOrderStatus(widget.o['id'] as String, s);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  Widget _row(String k, dynamic v) => v == null || '$v'.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 110, child: Text(k, style: const TextStyle(color: Colors.grey))),
            Expanded(child: SelectableText('$v')),
          ]),
        );

  @override
  Widget build(BuildContext context) {
    final o = widget.o;
    final items = (o['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final addr = [
      o['delivery_address'],
      if (o['building_number'] != null) 'عمارة ${o['building_number']}',
      if (o['floor_number'] != null) 'دور ${o['floor_number']}',
      if (o['apartment_number'] != null) 'شقة ${o['apartment_number']}',
      o['address_landmark'],
    ].where((e) => e != null && '$e'.isNotEmpty).join('، ');
    final status = '${o['status']}';
    return AlertDialog(
      title: Row(children: [Text('طلب #${o['order_number']}'), const SizedBox(width: 10), StatusChip(status)]),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _row('العميل', o['customer_name']),
            _row('التليفون', o['customer_phone']),
            if (o['restaurant_id'] is String && o['customer_phone'] is String)
              BlockPhoneButton(restaurantId: o['restaurant_id'] as String, phone: o['customer_phone'] as String),
            _row('النوع', o['order_type'] == 'delivery' ? 'توصيل' : 'استلام'),
            if (o['delivery_lat'] != null && o['delivery_lng'] != null)
              _row('المسافة', '${o['delivery_distance_km'] ?? '-'} كم'),
            if (o['delivery_lat'] != null && o['delivery_lng'] != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps?q=${o['delivery_lat']},${o['delivery_lng']}'),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('افتح موقع العميل على الخريطة'),
                ),
              ),
            _row('العنوان', addr),
            _row('ملاحظات', o['customer_notes']),
            _row('الدفع', '${payMethodAr['${o['payment_method']}'] ?? o['payment_method']} - ${payStatusAr['${o['payment_status']}'] ?? o['payment_status']}'),
            _row('الوقت', dt(o['created_at'])),
            _row('سبب الإلغاء', o['cancellation_reason']),
            const Divider(height: 24),
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(
                    child: Text(
                        '${it['quantity']} × ${it['name']}${it['variant'] != null ? ' (${it['variant']})' : ''}'
                        '${((it['modifiers'] as List?) ?? []).isNotEmpty ? '\n   + ${((it['modifiers'] as List).map((m) => m is Map ? (m['name'] ?? m) : m)).join('، ')}' : ''}'
                        '${it['notes'] != null ? '\n   ملاحظة: ${it['notes']}' : ''}'),
                  ),
                  Text(money(it['total_price'])),
                ]),
              ),
            const Divider(height: 24),
            _row('المجموع', money(o['subtotal'])),
            _row('التوصيل', money(o['delivery_fee'])),
            if (numOf(o['service_fee']) > 0) _row('رسوم الخدمة', money(o['service_fee'])),
            if (numOf(o['coupon_discount']) > 0) _row('الخصم', '- ${money(o['coupon_discount'])} ${o['coupon_code_snapshot'] ?? ''}'),
            _row('الإجمالي', money(o['total'])),
            _CourierBox('${o['id']}', status),
            const SizedBox(height: 16),
            if (status != 'delivered' && status != 'cancelled') ...[
              const Text('غيّر الحالة', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in orderStatuses.where((s) => s != 'new' && s != status))
                  OutlinedButton(
                    onPressed: _busy ? null : () => _set(s),
                    style: OutlinedButton.styleFrom(foregroundColor: statusColor[s]),
                    child: Text(statusAr[s]!),
                  ),
              ]),
            ],
          ]),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إغلاق'))],
    );
  }
}

/// مندوب الطلب (للتوصيل بسحابة بس): إسناد / نقل لمندوب تاني / سحب. مقفول بعد استلام الطلب من المتجر.
class _CourierBox extends StatefulWidget {
  final String orderId;
  final String status;
  const _CourierBox(this.orderId, this.status);
  @override
  State<_CourierBox> createState() => _CourierBoxState();
}

class _CourierBoxState extends State<_CourierBox> {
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
      toast(context, 'مفيش مندوب فاضي دلوقتي', error: true);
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
    await _run(() => Api.i.post('orders/${widget.orderId}/assign', {'courier_id': pick}), 'اتسند وبعتنا إشعار للمندوب');
  }

  void _remove() => setState(() {
        _confirmRemove = true;
        _picker = null;
      });

  Future<void> _doRemove() async {
    setState(() => _confirmRemove = false);
    await _run(() => Api.i.post('orders/${widget.orderId}/unassign', {}), 'اتسحب من المندوب');
  }

  Future<void> _doReissue() async {
    setState(() => _confirmCodes = false);
    setState(() => _busy = true);
    try {
      final r = await Api.i.post('orders/${widget.orderId}/reissue-codes', {}) as Map;
      if (mounted) setState(() => _newCodes = r.cast<String, dynamic>());
      if (mounted) toast(context, 'اتعملت أكواد جديدة');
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
                : 'مفيش مندوب لسه';
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Divider(height: 24),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (!can && (k != null)) const Padding(padding: EdgeInsets.only(top: 4), child: Text('الطلب اتسلّم من المتجر، مش بيتغير المندوب', style: TextStyle(color: Colors.grey, fontSize: 12.5))),
          if (can || k != null) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (can)
                OutlinedButton(onPressed: _busy ? null : () => _assign(k?['id'] as String?), child: Text(k == null ? 'إسناد لمندوب' : 'نقل لمندوب تاني')),
              if (can && (k != null || offer != null))
                OutlinedButton(
                    onPressed: _busy ? null : _remove,
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                    child: const Text('سحب من المندوب')),
              if (k != null)
                OutlinedButton.icon(
                    onPressed: () => setState(() => _showMap = !_showMap),
                    icon: const Icon(Icons.place_outlined, size: 18),
                    label: const Text('مكان المندوب')),
              if (d['can_reissue_codes'] == true)
                OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                              _confirmCodes = true;
                              _newCodes = null;
                            }),
                    child: const Text('أكواد جديدة')),
            ]),
            if (_picker != null) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _pick,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'المندوب (اللي مفيش معاه طلب)'),
                items: [
                  for (final k in _picker!)
                    DropdownMenuItem(
                        value: '${k['id']}',
                        child: Text('#${k['courier_number']}  ${k['name']}  •  ${k['phone']}  •  ${k['is_available'] == true ? 'متاح' : 'مش متاح'}'))
                ],
                onChanged: (v) => setState(() => _pick = v),
              ),
              const SizedBox(height: 8),
              Row(children: [
                TextButton(onPressed: () => setState(() => _picker = null), child: const Text('إلغاء')),
                const SizedBox(width: 8),
                FilledButton(
                    onPressed: _pick == null || _busy ? null : () => _doAssign(_pick!),
                    child: const Text('تأكيد')),
              ]),
            ],
            if (_confirmRemove) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: kDangerSoft, borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('سحب الطلب من المندوب؟ هيتعرض تلقائي على أقرب مندوب متاح، وتقدر تسنده لمندوب بنفسك.'),
                  const SizedBox(height: 6),
                  Row(children: [
                    TextButton(onPressed: () => setState(() => _confirmRemove = false), child: const Text('رجوع')),
                    const SizedBox(width: 8),
                    FilledButton(
                        onPressed: _busy ? null : _doRemove,
                        style: FilledButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('سحب')),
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
                  const Text('تغيير أكواد الطلب؟ الكود القديم هيتوقف فورًا، والمطعم هيشوف كود استلام جديد والعميل هيشوف كود تسليم جديد. لازم توصّل الكودين الجديدين لهم.'),
                  const SizedBox(height: 6),
                  Row(children: [
                    TextButton(onPressed: () => setState(() => _confirmCodes = false), child: const Text('رجوع')),
                    const SizedBox(width: 8),
                    FilledButton(onPressed: _busy ? null : _doReissue, child: const Text('تأكيد')),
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
                  TextButton(onPressed: () => setState(() => _newCodes = null), child: const Text('تمام')),
                ]),
              ),
            ],
          ],
        ]);
      },
    );
  }
}
