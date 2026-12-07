// نسخة من شاشة «نظرة عامة» قبل الـrefactor — عشان صورة «قبل». التغييرات: setState بلوك، والـApi فيك.
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/core/theme/app_colors.dart';

final beforeApi = _BeforeApi();

class _BeforeApi {
  Future<List<Map<String, dynamic>>> restaurants() async => kOvRestaurants;
  Future<List<Map<String, dynamic>>> orders() async => kOvOrders;
  Future<List<Map<String, dynamic>>> subs() async => kOvSubs;
  Future<dynamic> counts() async => kOvCounts;
  void clearCache() {}
}

const kOvRestaurants = <Map<String, dynamic>>[
  {'id': 'r1', 'name': 'متجر أول', 'is_active': true},
  {'id': 'r2', 'name': 'متجر تاني', 'is_active': true},
  {'id': 'r3', 'name': 'متجر مقفول', 'is_active': false},
];

const kOvOrders = <Map<String, dynamic>>[
  {'order_number': 1042, 'customer_name': 'أحمد سامي', 'created_at': '2026-12-07T09:15:00Z', 'total': 240, 'status': 'pending'},
  {'order_number': 1041, 'customer_name': 'منة الله', 'created_at': '2026-12-07T08:40:00Z', 'total': 95, 'status': 'delivered'},
];

const kOvSubs = <Map<String, dynamic>>[
  {'restaurant_id': 'r1', 'ends_at': '2027-12-06T00:00:00Z'},
];

const kOvCounts = <String, dynamic>{'today_revenue': 1250, 'new_count': 16, 'today_count': 3};

class OldOverviewPage extends StatefulWidget {
  final void Function(int) goTo;
  const OldOverviewPage({super.key, required this.goTo});
  @override
  State<OldOverviewPage> createState() => _OldOverviewPageState();
}

class _OldOverviewPageState extends State<OldOverviewPage> {
  Future<Map<String, List<Map<String, dynamic>>>>? _f;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = () async {
        final r = await Future.wait([
          beforeApi.restaurants(),
          // الكارت محتاج آخر ٨ طلبات بس، والأرقام بتيجي من عدّاد السيرفر: قبل كده كنا بنسحب
          // ٢٠٠ صف (٤٧ كيلوبايت) على كل تحميل للشاشة ونحسب في المتصفح.
          beforeApi.orders(),
          beforeApi.subs(),
          beforeApi.counts(),
        ]);
        final counts = (r[3] as Map).cast<String, dynamic>();
        return <String, List<Map<String, dynamic>>>{
          'restaurants': r[0] as List<Map<String, dynamic>>,
          'orders': r[1] as List<Map<String, dynamic>>,
          'subs': r[2] as List<Map<String, dynamic>>,
          'counts': [counts],
        };
      }();
    });
  }

  Widget _cols(BuildContext context, List<Widget> kids) {
    if (isNarrow(context) || MediaQuery.of(context).size.width < 900) {
      return Column(children: [
        for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(height: 14), SizedBox(width: double.infinity, child: kids[i])],
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(width: 14), Expanded(child: kids[i])],
    ]);
  }

  // الكارت المشترك في core/widgets (نفس الشكل اللي كان هنا، اتعمم عشان التقارير المالية تستخدمه)
  Widget _stat(String label, String value, IconData icon, {Color? color, VoidCallback? onTap, String? tip}) =>
      StatCard(label: label, value: value, icon: icon, color: color, onTap: onTap, tip: tip);

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Future<void> _reload() async {
    beforeApi.clearCache();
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
      PageHeader(kNavOverview, actions: [
        IconButton(onPressed: () { beforeApi.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: kRefresh),
      ]),
      Expanded(
        child: Loader<Map<String, List<Map<String, dynamic>>>>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final rs = d['restaurants']!;
            final os = d['orders']!;
            final subs = d['subs']!;
            final counts = d['counts']!.first;
            final now = DateTime.now();
            final revenue = numOf(counts['today_revenue']);
            final newCount = numOf(counts['new_count']).toInt();
            final todayCount = numOf(counts['today_count']).toInt();
            final active = rs.where((r) => r['is_active'] == true).length;

            // latest active subscription per restaurant
            final latest = <String, Map<String, dynamic>>{};
            for (final s in subs) {
              final id = s['restaurant_id'] as String;
              final cur = latest[id];
              if (cur == null ||
                  (DateTime.tryParse('${s['ends_at']}') ?? DateTime(2000))
                      .isAfter(DateTime.tryParse('${cur['ends_at']}') ?? DateTime(2000))) {
                latest[id] = s;
              }
            }
            final soon = <Map<String, dynamic>>[];
            for (final r in rs) {
              final s = latest[r['id']];
              final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
              if (s == null || end == null || end.difference(now).inDays <= 30) {
                soon.add({'name': '${r['name']}', 'end': end});
              }
            }

            return ListView(padding: pagePad(context, top: 16), children: [
              Wrap(spacing: 14, runSpacing: 14, children: [
                _stat(kOverviewActiveStores, '$active / ${rs.length}', Icons.storefront,
                    tip: kOverviewActiveStoresTip,
                    onTap: () => widget.goTo(2)),
                _stat(kOverviewNewOrders, '$newCount', Icons.notifications_active,
                    color: kInfoBlue,
                    tip: kOverviewNewOrdersTip,
                    onTap: () => widget.goTo(1)),
                _stat(kOverviewTodayOrders, '$todayCount', Icons.receipt_long,
                    color: kPurple,
                    tip: kOverviewTodayOrdersAllTip,
                    onTap: () => widget.goTo(1)),
                _stat(kOverviewTodayRevenue, money(revenue), Icons.payments, color: kSuccessDeep,
                    tip: kOverviewTodayOrdersTip),
              ]),
              const SizedBox(height: 24),
              _cols(context, [
                DSection(kOverviewLatestOrders, Icons.receipt_long_outlined, [
                  if (os.isEmpty) const Text(kNoOrders),
                  for (final o in os.take(8))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('#${o['order_number']}  ${o['customer_name'] ?? ''}'),
                      subtitle: Text('${dt(o['created_at'])}  •  ${money(o['total'])}'),
                      trailing: StatusChip('${o['status']}'),
                    ),
                ], hint: kOverviewLatestOrdersTip),
                DSection(kOverviewExpiringSubs, Icons.event_busy_outlined, [
                  if (soon.isEmpty) const Text(kOverviewSubsHealthy),
                  for (final s in soon)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.warning_amber, color: kWarn),
                      title: Text('${s['name']}'),
                      subtitle: Text(s['end'] == null
                          ? kOverviewNoSubscription
                          : ((s['end'] as DateTime).isBefore(now)
                              ? 'انتهى ${dOnly(s['end'].toString())}'
                              : 'ينتهي ${dOnly(s['end'].toString())}')),
                    ),
                ], hint: kOverviewExpiringSubsTip),
              ]),
            ]);
          },
        ),
      ),
    ]),
    );
  }
}
