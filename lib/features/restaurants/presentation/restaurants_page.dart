import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../domain/restaurants_data.dart';
import 'restaurant_form.dart';
import 'subscription_form.dart';
import 'hours_form.dart';

class RestaurantsPage extends StatefulWidget {
  const RestaurantsPage({super.key});
  @override
  State<RestaurantsPage> createState() => _RestaurantsPageState();
}


class _RestaurantsPageState extends State<RestaurantsPage> {
  Future<RestaurantsData>? _f;
  RestaurantsData? _cache;
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = () async {
        final r = await Future.wait<dynamic>([
          Api.i.get('governorates'),
          Api.i.list('restaurants'),
          Api.i.list('subscriptions'),
          Api.i.list('plans'),
          Api.i.list('districts'),
          Api.i.list('areas'),
          Api.i.list('zones'),
          Api.i.list('items'),
        ]);
        List<Map<String, dynamic>> l(int i) => (r[i] as List).cast<Map<String, dynamic>>();
        final data = RestaurantsData(l(1), l(2), l(3),
            ((r[0] as Map)['governorates'] as List).cast<Map<String, dynamic>>(), l(4), l(5),
            zoneCount: RestaurantsData.countBy(l(6), activeOnly: true), itemCount: RestaurantsData.countBy(l(7)));
        _cache = data;
        return data;
      }();
    });
  }

  Future<void> _edit(Map<String, dynamic>? r) async {
    final d = _cache;
    if (d == null) return;
    final ok = await showDialog<bool>(context: context, builder: (_) => RestaurantForm(r, d));
    if (ok == true) _load();
  }

  Future<void> _hours(Map<String, dynamic> r) async {
    List<Map<String, dynamic>> hours;
    try {
      hours = await Api.i.getHours(r['id'] as String);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return;
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(context: context, builder: (_) => RestaurantHoursForm(r, hours));
    if (ok == true) _load();
  }

  Future<void> _archive(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'أرشفة "${r['name']}"؟ هيتشال من الموقع ومن اختيارات العملاء، وبياناته وطلباته بتفضل محفوظة وتقدر ترجعه في أي وقت.',
        ok: 'أرشفة');
    if (!yes) return;
    try {
      await Api.i.post('restaurants/${r['id']}/archive', {});
      if (mounted) toast(context, 'اتأرشف');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _restore(Map<String, dynamic> r) async {
    final yes = await confirmDialog(context, 'استرجاع "${r['name']}"؟ هيرجع يظهر للعملاء تاني.', ok: 'استرجاع');
    if (!yes) return;
    try {
      await Api.i.post('restaurants/${r['id']}/restore', {});
      if (mounted) toast(context, 'اتسترجع');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _hardDelete(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'حذف "${r['name']}" نهائي؟ الحذف النهائي للمطاعم اللي لسه مفيش عليها طلبات أو اشتراكات بس. '
        'لو عليها أي سجل مالي، الأرشفة هي الطريقة الآمنة.',
        ok: 'حذف نهائي');
    if (!yes) return;
    try {
      await Api.i.remove('restaurants', r['id'] as String);
      if (mounted) toast(context, 'اتحذف');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _sub(RestaurantsData d, Map<String, dynamic> r) async {
    final ok = await showDialog<bool>(
        context: context, builder: (_) => RestaurantSubForm(d.plans, r, d.subOf(r['id'] as String)));
    if (ok == true) _load();
  }

  Future<void> _rotate(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context, 'هيتولد كود جديد لتطبيق "${r['name']}" والكود القديم هيبطل ويتفصل التطبيق المربوط. تكمل؟');
    if (!yes) return;
    try {
      final code = await Api.i.rotateCode(r['id'] as String);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('كود تفعيل ${r['name']}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            SelectableText(code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            const Text('الكود بيظهر مرة واحدة بس. انسخه وابعته لصاحب المطعم.',
                style: TextStyle(color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: () => copyText(c, code), child: const Text('نسخ')),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text('تم')),
          ],
        ),
      );
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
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
      PageHeader('المطاعم', actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text('مطعم جديد')),
      ]),
      Expanded(
        child: Loader<RestaurantsData>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final rows = d.restaurants
                .where((r) => _showArchived ? r['archived_at'] != null : r['archived_at'] == null)
                .toList();
            final archivedCount = d.restaurants.where((r) => r['archived_at'] != null).length;
            final chip = Row(mainAxisSize: MainAxisSize.min, children: [
              FilterChip(
                label: Text('المحذوفة ($archivedCount)'),
                selected: _showArchived,
                onSelected: (v) => setState(() => _showArchived = v),
              ),
            ]);
            if (rows.isEmpty) {
              return ListView(padding: pagePad(context), children: [
                chip,
                const SizedBox(height: 12),
                emptyState(_showArchived ? 'مفيش مطاعم محذوفة' : 'مفيش مطاعم'),
              ]);
            }
            return ListView.separated(
              padding: pagePad(context),
              itemCount: rows.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (c, i) {
                if (i == 0) return chip;
                final r = rows[i - 1];
                final s = d.subOf(r['id'] as String);
                final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
                final expired = end == null || end.isBefore(DateTime.now());
                final active = r['is_active'] == true;
                final published = r['is_published'] == true;
                final accepting = r['is_accepting_orders'] == true;
                final archived = r['archived_at'] != null;
                final MaterialColor statusColor = archived || !active
                    ? Colors.red
                    : !published
                        ? Colors.orange
                        : !accepting
                            ? Colors.amber
                            : Colors.green;
                final statusText = archived
                    ? 'محذوف (مؤرشف)'
                    : !active
                    ? 'متوقف'
                    : !published
                        ? 'مش ظاهر للعملاء'
                        : !accepting
                            ? 'مقفول للطلبات'
                            : 'شغال';
                return _card(d, r, s, expired, statusText, statusColor);
              },
            );
          },
        ),
      ),
    ]),
    );
  }


  Widget _card(RestaurantsData d, Map<String, dynamic> r, Map<String, dynamic>? s, bool expired, String statusText,
      MaterialColor statusColor) {
    final custOpen = r['customer_open'] == true;
    final place = d.place(r);
    final phone = '${r['phone'] ?? ''}';
    final subText = s == null
        ? 'مفيش اشتراك'
        : '${s['plan_name_snapshot']}  •  ${expired ? 'انتهى' : 'ينتهي'} ${dOnly(s['ends_at'])}';
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _details(d, r),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Text('${r['name']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.35))),
              const SizedBox(width: 8),
              _pill(statusText, statusColor),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_left, color: Colors.grey),
            ]),
            const SizedBox(height: 8),
            if ('${r['store_type'] ?? ''}'.isNotEmpty) _info(Icons.category_outlined, '${r['store_type']}'),
            if (phone.isNotEmpty) _info(Icons.phone_outlined, phone, ltr: true),
            if (place.isNotEmpty) _info(Icons.place_outlined, place),
            _info(Icons.workspace_premium_outlined, subText,
                color: expired ? Colors.red.shade800 : null),
            if (r['archived_at'] == null) _warnChips(d, r),
            if (!custOpen && r['archived_at'] == null)
              _info(Icons.visibility_off_outlined, 'مقفول عند العميل', color: Colors.red.shade800),
          ]),
        ),
      ),
    );
  }

  Widget _warnChips(RestaurantsData d, Map<String, dynamic> r) {
    final w = d.warnings(r);
    if (w.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 6, runSpacing: 6, children: [
        for (final t in w)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                border: Border.all(color: const Color(0xFFF59E0B)),
                borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.warning_amber_rounded, size: 15, color: Color(0xFFB45309)),
              const SizedBox(width: 4),
              Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF92400E))),
            ]),
          ),
      ]),
    );
  }

  Widget _pill(String t, MaterialColor c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
        child: Text(t, style: TextStyle(color: c.shade800, fontWeight: FontWeight.w700, fontSize: 12, height: 1.4)),
      );

  Widget _info(IconData i, String t, {bool ltr = false, Color? color}) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(children: [
          Icon(i, size: 16, color: color ?? Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
              child: Text(t,
                  textDirection: ltr ? TextDirection.ltr : null,
                  textAlign: ltr ? TextAlign.right : null,
                  style: TextStyle(fontSize: 13.5, height: 1.5, color: color ?? Colors.grey.shade800))),
        ]),
      );

  Future<void> _details(RestaurantsData d, Map<String, dynamic> r0) async {
    final r = Map<String, dynamic>.from(r0);
    final s = d.subOf(r['id'] as String);
    final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
    final expired = end == null || end.isBefore(DateTime.now());
    final archived = r['archived_at'] != null;
    // actions that open another dialog close the sheet first
    void then(VoidCallback f) {
      Navigator.of(context).pop();
      f();
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sc) => StatefulBuilder(builder: (sc, setS) {
        Widget sw(String label, String field, {bool dflt = false}) {
          final v = dflt ? r[field] != false : r[field] == true;
          return SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(label, style: const TextStyle(fontSize: 14.5)),
            value: v,
            onChanged: (nv) async {
              try {
                await Api.i.update('restaurants', r['id'] as String, {field: nv});
                setS(() => r[field] = nv);
                _load();
              } catch (e) {
                if (mounted) toast(context, errText(e), error: true);
              }
            },
          );
        }

        Widget card(String title, List<Widget> kids) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF8F6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE9E3DE)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 6),
                ...kids,
              ]),
            );
        Widget row2(Widget a, Widget? b) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Expanded(child: a),
              const SizedBox(width: 10),
              Expanded(child: b ?? const SizedBox()),
            ]));
        Widget btn(IconData i, String t, VoidCallback f, {Color? color}) => SizedBox(
            height: 48,
            child: OutlinedButton.icon(
                onPressed: f,
                style: color == null ? null : OutlinedButton.styleFrom(foregroundColor: color),
                icon: Icon(i, size: 18),
                label: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis)));
        final statusText = archived
            ? 'مؤرشف'
            : r['is_active'] != true
                ? 'متوقف'
                : r['is_published'] != true
                    ? 'مش ظاهر للعملاء'
                    : r['is_accepting_orders'] != true
                        ? 'مقفول للطلبات'
                        : 'شغال';
        final MaterialColor statusColor = archived || r['is_active'] != true
            ? Colors.red
            : r['is_published'] != true
                ? Colors.orange
                : r['is_accepting_orders'] != true
                    ? Colors.amber
                    : Colors.green;
        final place = d.place(r);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Text('${r['name']}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.35))),
              const SizedBox(width: 8),
              _pill(statusText, statusColor),
            ]),
            const SizedBox(height: 4),
            Text('sahabah.vercel.app/${r['slug']}',
                textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            if (!archived && d.warnings(r).isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    border: Border.all(color: const Color(0xFFF59E0B)),
                    borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _warnChips(d, r),
                  const SizedBox(height: 8),
                  Text(
                      [
                        if ((d.zoneCount[r['id']] ?? 0) == 0)
                          'المطعم مش هيظهر للعملاء في الرئيسية لحد ما تضيف له منطقة توصيل واحدة على الأقل من مناطق التوصيل.',
                        if ((d.itemCount[r['id']] ?? 0) == 0) 'ومفيش له أصناف في المنيو لسه.',
                      ].join(' '),
                      style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF92400E))),
                ]),
              ),
            card('معلومات المطعم', [
              if ('${r['phone'] ?? ''}'.isNotEmpty) _info(Icons.phone_outlined, '${r['phone']}', ltr: true),
              if ('${r['store_type'] ?? ''}'.isNotEmpty) _info(Icons.category_outlined, '${r['store_type']}'),
              if ('${r['branch_name'] ?? ''}'.isNotEmpty) _info(Icons.account_tree_outlined, '${r['branch_name']}'),
              if (place.isNotEmpty) _info(Icons.place_outlined, place),
              if ('${r['address'] ?? ''}'.isNotEmpty) _info(Icons.home_outlined, '${r['address']}'),
              _info(Icons.workspace_premium_outlined,
                  s == null ? 'مفيش اشتراك' : '${s['plan_name_snapshot']}  •  ${expired ? 'انتهى' : 'ينتهي'} ${dOnly(s['ends_at'])}',
                  color: expired ? Colors.red.shade800 : null),
              _info(Icons.local_offer_outlined, _badgeStatus(r)),
              _info(Icons.storefront_outlined, _custStatus(r),
                  color: r['customer_open'] == true ? Colors.green.shade800 : Colors.red.shade800),
            ]),
            card('الحالة', [
              sw('شغال', 'is_active'),
              sw('ظاهر للعملاء', 'is_published'),
              sw('بيستقبل طلبات', 'is_accepting_orders'),
            ]),
            card('طرق الدفع', [
              sw('كاش عند الاستلام', 'accepts_cash', dflt: true),
              sw('فيزا', 'accepts_card', dflt: true),
              sw('محفظة', 'accepts_wallet', dflt: true),
            ]),
            const SizedBox(height: 20),
            const Text('إجراءات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 10),
            row2(btn(Icons.edit, 'تعديل', () => then(() => _edit(r))),
                btn(Icons.schedule, 'ساعات العمل', () => then(() => _hours(r)))),
            row2(btn(Icons.workspace_premium, 'الاشتراك', () => then(() => _sub(d, r))),
                btn(Icons.key, 'كود التطبيق', () => then(() => _rotate(r)))),
            row2(
                btn(Icons.link, 'نسخ رابط المنيو',
                    () => copyText(context, 'https://sahabah.vercel.app/${r['slug']}')),
                archived ? btn(Icons.restore, 'استرجاع', () => then(() => _restore(r))) : null),
            if (!archived) ...[
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 10),
              row2(btn(Icons.archive_outlined, 'أرشفة', () => then(() => _archive(r))),
                  btn(Icons.delete_outline, 'حذف نهائي', () => then(() => _hardDelete(r)), color: Colors.red.shade700)),
            ],
          ]),
        );
      }),
    );
  }

  String _badgeStatus(Map<String, dynamic> r) {
    if (r['badge_enabled'] != true) return 'الشارة: متوقفة';
    final s = DateTime.tryParse('${r['badge_starts_at'] ?? ''}')?.toLocal();
    final e = DateTime.tryParse('${r['badge_ends_at'] ?? ''}')?.toLocal();
    String f(DateTime t) => '${t.year}/${t.month.toString().padLeft(2, '0')}/${t.day.toString().padLeft(2, '0')} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    if (s != null && s.isAfter(now)) return 'الشارة: هتبدأ ${f(s)}';
    if (e != null && !e.isAfter(now)) return 'الشارة: انتهت ${f(e)}';
    return e == null ? 'الشارة: شغالة من غير نهاية' : 'الشارة: شغالة وتنتهي ${f(e)}';
  }

  String _custStatus(Map<String, dynamic> r) {
    if (r['customer_open'] == true) return 'عند العميل: مفتوح';
    const names = {
      'archived': 'مؤرشف',
      'inactive': 'متوقف',
      'unpublished': 'مش ظاهر',
      'not_accepting': 'مش بيستقبل طلبات',
      'no_subscription': 'الاشتراك منتهي',
      'outside_hours': 'برة ساعات العمل',
    };
    final rs = ((r['closed_reasons'] as List?) ?? const []).map((x) => names['$x'] ?? '$x').toList();
    final h = r['hours_today'];
    final hs = h != null && '$h'.isNotEmpty && rs.contains('برة ساعات العمل')
        ? (h == 'closed' ? ' (إجازة النهاردة)' : ' (النهاردة $h)')
        : '';
    return 'عند العميل: مقفول - ${rs.join('، ')}$hs';
  }
}

