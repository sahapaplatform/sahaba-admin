import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import 'package:url_launcher/url_launcher.dart';
import 'blocked_phones.dart';
import '../../couriers/presentation/courier_location.dart';
import '../../../core/theme/app_colors.dart';
import 'order_dialog.dart';
import 'courier_box.dart';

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
    final r = await showDialog<dynamic>(context: context, builder: (_) => OrderDialog(o));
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
        title: const Text(kCancelOrder),
        content: TextField(controller: ctl, decoration: const InputDecoration(labelText: kCancelReasonOptional)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text(kBack)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text(kCancelOrder)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.i.setOrderStatus(o['id'] as String, 'cancelled', reason: ctl.text);
      if (mounted) toast(context, kOrderCancelled);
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
      PageHeader(kNavOrders, actions: [
        IconButton(
            onPressed: () => showDialog(
                context: context, builder: (_) => BlockedPhonesDialog(restaurants: _rs, restaurantId: _rid)),
            icon: const Icon(Icons.block),
            tooltip: blockedPhonesTitle),
        IconButton(onPressed: () => _load(), icon: const Icon(Icons.refresh), tooltip: kRefresh),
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
              decoration: const InputDecoration(labelText: kStatus, isDense: true, border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text(kAllStatuses)),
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
            if (os.isEmpty) return emptyPage(kNoOrders);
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
                          child: const Text(kLoadMore)));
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
                      o['order_type'] == 'delivery' ? kDeliveryType : kPickup,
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








