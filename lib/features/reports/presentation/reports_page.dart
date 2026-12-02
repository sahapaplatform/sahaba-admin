import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../billing/presentation/billing_page.dart' show kMonthsAr;

/// شاشة التقارير (٢ ديسمبر، بطلب أحمد): ٦ تقارير قراءة بس من دوال private.report_* (db/022)
/// عبر GET admin/reports?type=... — كلها على مصادر الحساب المدققة: الأرقام المالية من
/// الطلبات المتسلمة بس، ودخل المنصة من restaurant_billing_entries زي finance_overview بالظبط.
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String _type = 'items'; // items | platform | cancellations | peak | coupons | idle
  late DateTime _month = () { final n = DateTime.now(); return DateTime(n.year, n.month, 1); }();
  List<Map<String, dynamic>> _rs = [];
  String? _rid; // مطلوب لمبيعات الأصناف، اختياري للإلغاءات والذروة
  int _days = 7;
  Future<Map<String, dynamic>>? _f;

  static const _types = [
    ('items', 'مبيعات الأصناف'),
    ('platform', 'دخل المنصة'),
    ('cancellations', 'الإلغاءات'),
    ('peak', 'أوقات الذروة'),
    ('coupons', 'الكوبونات'),
    ('idle', 'المتاجر الخاملة'),
  ];

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (mounted) setState(() { _rs = r; _rid ??= r.isEmpty ? null : '${r.first['id']}'; _load(); });
    }).catchError((_) { _load(); });
  }

  void _load() => setState(() => _f = _fetch());

  Future<Map<String, dynamic>> _fetch() async {
    Api.i.clearCache();
    final m = '${_month.year}-${'${_month.month}'.padLeft(2, '0')}-01';
    return await Api.i.get('reports', query: {
      'type': _type,
      if (_type == 'items' || _type == 'cancellations' || _type == 'peak' || _type == 'coupons') 'month': m,
      if (_rid != null && _type != 'platform' && _type != 'coupons' && _type != 'idle') 'restaurant_id': _rid!,
      if (_type == 'idle') 'days': '$_days',
    }) as Map<String, dynamic>;
  }

  bool get _isCurrentMonth {
    final n = DateTime.now();
    return _month.year == n.year && _month.month == n.month;
  }

  void _shift(int d) => setState(() {
        _month = DateTime(_month.year, _month.month + d, 1);
        _load();
      });

  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try { await _f; } catch (_) {}
  }

  Widget _monthNav() => Row(children: [
        IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_right), tooltip: 'الشهر اللي فات'),
        Expanded(child: Center(child: Text('${kMonthsAr[_month.month - 1]} ${_month.year}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)))),
        IconButton(onPressed: _isCurrentMonth ? null : () => _shift(1), icon: const Icon(Icons.chevron_left), tooltip: 'الشهر اللي بعده'),
      ]);

  Widget _row(String title, String value, {Color? color, String? sub}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (sub != null) Text(sub, style: const TextStyle(fontSize: 11.5, color: Colors.black45)),
          ])),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ]),
      );

  Widget _bar(String label, int n, int max, {double width = 200}) {
    final h = max == 0 ? 0.0 : (n / max);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text('$n', style: const TextStyle(fontSize: 10, color: Colors.black54)),
        const SizedBox(height: 3),
        Container(
          width: width < 60 ? width : 26,
          height: 4 + 90 * h,
          decoration: BoxDecoration(color: n == max && max > 0 ? const Color(0xFFF08C00) : kBrand.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Colors.black54)),
      ]),
    );
  }

  // ---------- التقارير ----------

  List<Widget> _itemsReport(Map<String, dynamic> d) {
    final items = (d['items'] as List).cast<Map<String, dynamic>>();
    final totalRev = items.fold<num>(0, (a, i) => a + numOf(i['revenue']));
    final totalQty = items.fold<num>(0, (a, i) => a + numOf(i['qty']));
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: 'أصناف اتباعت', value: '${items.length}', icon: Icons.lunch_dining_outlined, tip: 'عدد الأصناف المختلفة اللي اتباعت في طلبات متسلمة الشهر ده.'),
        StatCard(label: 'إجمالي القطع', value: '$totalQty', icon: Icons.inventory_2_outlined, tip: 'مجموع الكميات المباعة من كل الأصناف في الطلبات المتسلمة.'),
        StatCard(label: 'إيراد الأصناف', value: money(totalRev), icon: Icons.payments_outlined, color: const Color(0xFF2F9E44), tip: 'مجموع أسعار الأصناف (بعد خصومات الأصناف وقت الطلب) في الطلبات المتسلمة — قبل رسوم التوصيل والخدمة.'),
      ]),
      const SizedBox(height: 8),
      if (items.isEmpty) emptyState('مفيش مبيعات متسلمة للمتجر ده في الشهر ده'),
      if (items.isNotEmpty) const Padding(padding: EdgeInsets.only(bottom: 6, right: 4), child: Text('مرتبة من الأعلى إيراد للأقل — أول القايمة الأكثر مبيعا وآخرها الأقل.', style: TextStyle(fontSize: 12, color: Colors.black54))),
      for (var i = 0; i < items.length; i++)
        Card(
          child: ListTile(
            dense: true,
            leading: CircleAvatar(radius: 13, backgroundColor: i == 0 ? const Color(0xFFF08C00).withValues(alpha: 0.15) : kBrand.withValues(alpha: 0.08), child: Text('${i + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: i == 0 ? const Color(0xFFF08C00) : kBrand))),
            title: Text(items[i]['variant'] == null || '${items[i]['variant']}'.isEmpty ? '${items[i]['name']}' : '${items[i]['name']} (${items[i]['variant']})'),
            subtitle: Text('${items[i]['qty']} قطعة في ${items[i]['orders']} طلب'),
            trailing: Text(money(items[i]['revenue']), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
    ];
  }

  List<Widget> _platformReport(Map<String, dynamic> d) {
    final months = (d['months'] as List).cast<Map<String, dynamic>>().reversed.toList();
    final cur = months.isEmpty ? null : months.first;
    final prev = months.length < 2 ? null : months[1];
    return [
      if (cur != null)
        Wrap(spacing: 8, runSpacing: 8, children: [
          StatCard(label: 'دخل ${kMonthsAr[DateTime.parse('${cur['month']}').month - 1]}', value: money(cur['total_income']), icon: Icons.trending_up, color: const Color(0xFF2F9E44), tip: 'دخل سحابة الحقيقي في الشهر: العمولات + رسوم الاشتراكات + رسوم توصيل سحابة + رسوم العميل.'),
          if (prev != null)
            StatCard(label: 'دخل ${kMonthsAr[DateTime.parse('${prev['month']}').month - 1]}', value: money(prev['total_income']), icon: Icons.trending_flat, tip: 'الشهر اللي قبله بنفس القاعدة للمقارنة.'),
          StatCard(label: 'طلبات متسلمة', value: '${cur['delivered_orders']}', icon: Icons.receipt_long_outlined, tip: 'الطلبات المتسلمة في الشهر الحالي — أساس كل الأرقام المالية.'),
        ]),
      const SizedBox(height: 8),
      for (final m in months)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('${kMonthsAr[DateTime.parse('${m['month']}').month - 1]} ${DateTime.parse('${m['month']}').year}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text(money(m['total_income']), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2F9E44))),
              ]),
              const Divider(height: 14),
              _row('العمولات', money(m['commission'])),
              _row('رسوم الاشتراكات', money(m['subscription_fees'])),
              _row('رسوم توصيل سحابة', money(m['delivery_fees'])),
              _row('رسوم العميل', money(m['customer_fees'])),
              _row('رسوم بوابة الدفع (تحصيل من المتاجر)', money(m['payment_fees']), color: Colors.black54),
              _row('ضريبة محصلة (للمصلحة مش لسحابة)', money(m['tax_collected']), color: Colors.black54),
              _row('طلبات متسلمة', '${m['delivered_orders']}', color: Colors.black54),
            ]),
          ),
        ),
    ];
  }

  List<Widget> _cancelReport(Map<String, dynamic> d) {
    final rs = (d['restaurants'] as List).cast<Map<String, dynamic>>();
    final totalO = rs.fold<num>(0, (a, r) => a + numOf(r['total_orders']));
    final totalC = rs.fold<num>(0, (a, r) => a + numOf(r['cancelled']));
    final pct = totalO == 0 ? 0 : (totalC * 100 / totalO);
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: 'طلبات الشهر', value: '$totalO', icon: Icons.receipt_long_outlined, tip: 'كل الطلبات اللي اتعملت في الشهر المعروض (بكل حالاتها).'),
        StatCard(label: 'ملغية', value: '$totalC', icon: Icons.cancel_outlined, color: Colors.red.shade700, tip: 'الطلبات اللي حالتها ملغي — من العميل أو المتجر أو انتهاء مهلة الدفع.'),
        StatCard(label: 'نسبة الإلغاء', value: '${pct.toStringAsFixed(2)}%', icon: Icons.percent, color: totalC == 0 ? const Color(0xFF2F9E44) : Colors.red.shade700, tip: 'الملغي من إجمالي طلبات الشهر بالظبط لرقمين عشريين.'),
      ]),
      const SizedBox(height: 8),
      if (rs.isEmpty) emptyState('مفيش طلبات في الشهر ده'),
      for (final r in rs)
        Card(
          child: ListTile(
            dense: true,
            leading: Icon(Icons.storefront_outlined, color: kBrand),
            title: Text('#${r['short_no']} ${r['name']}'),
            subtitle: Text([
              '${r['cancelled']} من ${r['total_orders']} طلب',
              if ((r['reasons'] as Map).isNotEmpty)
                ...(r['reasons'] as Map).entries.map((e) => '${_reasonAr('${e.key}')}: ${e.value}'),
            ].join(' • ')),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (numOf(r['cancelled']) == 0 ? const Color(0xFF2F9E44) : Colors.red.shade700).withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${r['cancel_pct']}%', style: TextStyle(fontWeight: FontWeight.bold, color: numOf(r['cancelled']) == 0 ? const Color(0xFF2F9E44) : Colors.red.shade700)),
            ),
          ),
        ),
    ];
  }

  String _reasonAr(String r) => const {
        'payment_timeout': 'انتهاء مهلة الدفع',
        'customer': 'العميل لغى',
        'customer_cancelled': 'العميل لغى',
        'restaurant': 'المتجر لغى',
        'restaurant_cancelled': 'المتجر لغى',
        'غير محدد': 'من غير سبب مسجل',
      }[r] ?? r;

  List<Widget> _peakReport(Map<String, dynamic> d) {
    final hours = (d['by_hour'] as List).cast<Map<String, dynamic>>();
    final days = (d['by_weekday'] as List).cast<Map<String, dynamic>>();
    final maxH = hours.fold<int>(0, (a, h) => numOf(h['orders']).toInt() > a ? numOf(h['orders']).toInt() : a);
    final maxD = days.fold<int>(0, (a, x) => numOf(x['orders']).toInt() > a ? numOf(x['orders']).toInt() : a);
    const dowAr = ['الأحد', 'الاثنين', 'التلات', 'الأربع', 'الخميس', 'الجمعة', 'السبت'];
    return [
      DSection('الطلبات بالساعة', Icons.schedule_outlined, [
        SizedBox(
          height: 130,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final h in hours) _bar('${h['hour']}', numOf(h['orders']).toInt(), maxH),
              ]),
            ),
          ),
        ),
      ], hint: 'عدد الطلبات غير الملغية في كل ساعة من اليوم (بتوقيت القاهرة) خلال الشهر المعروض. العمود البرتقالي هو ساعة الذروة.'),
      DSection('الطلبات بيوم الأسبوع', Icons.calendar_view_week_outlined, [
        SizedBox(
          height: 130,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final x in days) _bar(dowAr[numOf(x['dow']).toInt()], numOf(x['orders']).toInt(), maxD, width: 40),
          ]),
        ),
      ], hint: 'عدد الطلبات غير الملغية في كل يوم من الأسبوع خلال الشهر المعروض. العمود البرتقالي هو أكثر يوم عليه طلبات.'),
    ];
  }

  List<Widget> _couponReport(Map<String, dynamic> d) {
    final cs = (d['coupons'] as List).cast<Map<String, dynamic>>();
    final totalDisc = cs.fold<num>(0, (a, c) => a + numOf(c['month_discount']));
    final totalUses = cs.fold<num>(0, (a, c) => a + numOf(c['month_uses']));
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: 'استخدامات الشهر', value: '$totalUses', icon: Icons.confirmation_number_outlined, tip: 'عدد الطلبات المتسلمة اللي اتطبق عليها كوبون في الشهر المعروض.'),
        StatCard(label: 'تكلفة الكوبونات', value: money(totalDisc), icon: Icons.sell_outlined, color: Colors.red.shade700, tip: 'إجمالي خصم الكوبونات في طلبات الشهر المتسلمة — دي التكلفة الفعلية على سحابة.'),
      ]),
      const SizedBox(height: 8),
      if (cs.isEmpty) emptyState('مفيش كوبونات مستخدمة'),
      for (final c in cs)
        Card(
          child: ListTile(
            dense: true,
            leading: Icon(Icons.confirmation_number_outlined, color: kBrand),
            title: Text('${c['code']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${c['restaurant_name'] ?? 'كل المتاجر'} • ${c['month_uses']} استخدام الشهر ده • ${c['lifetime_uses']} من أوله'),
            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(money(c['month_discount']), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade700)),
              Text('طلبات بـ ${money(c['month_orders_total'])}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
            ]),
          ),
        ),
    ];
  }

  List<Widget> _idleReport(Map<String, dynamic> d) {
    final ss = (d['stores'] as List).cast<Map<String, dynamic>>();
    final never = ss.where((s) => s['last_order_at'] == null).length;
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: 'متاجر خاملة', value: '${ss.length}', icon: Icons.snooze_outlined, color: const Color(0xFFF08C00), tip: 'متاجر شغالة مفيهاش أي طلب (غير ملغي) من $_days يوم أو أكتر.'),
        StatCard(label: 'من غير أي طلب خالص', value: '$never', icon: Icons.new_releases_outlined, color: Colors.red.shade700, tip: 'متاجر شغالة معمرها ما استلمت طلب — دي أولوية المتابعة.'),
      ]),
      const SizedBox(height: 8),
      if (ss.isEmpty) emptyState('كل المتاجر الشغالة عليها طلبات — مفيش خمول'),
      for (final s in ss)
        Card(
          child: ListTile(
            dense: true,
            leading: Icon(Icons.storefront_outlined, color: s['last_order_at'] == null ? Colors.red.shade700 : const Color(0xFFF08C00)),
            title: Text('#${s['short_no']} ${s['name']}${s['branch_name'] != null ? ' - ${s['branch_name']}' : ''}'),
            subtitle: Text(s['last_order_at'] == null
                ? 'معمرها ما استلمت طلب'
                : 'آخر طلب ${dt(s['last_order_at'])} • من ${s['idle_day_count']} يوم'),
            trailing: s['subscription_ends_at'] == null
                ? null
                : Text('اشتراكه ينتهي ${dOnly(s['subscription_ends_at'])}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
          ),
        ),
    ];
  }

  String get _hint => switch (_type) {
        'items' => 'مبيعات كل صنف في المتجر المختار من الطلبات المتسلمة بس (الملغي والشغال مش بيدخل) — الكمية والإيراد وعدد الطلبات، مرتبة من الأعلى للأقل.',
        'platform' => 'دخل سحابة شهر بشهر: العمولات ورسوم الاشتراكات ورسوم التوصيل من دفتر الحسابات المدقق، ورسوم العميل من الطلبات المتسلمة. رسوم بوابة الدفع والضريبة معروضة لوحدها لأنها تحصيل لطرف تالت مش دخل.',
        'cancellations' => 'نسبة الإلغاء لكل متجر في الشهر مع أسبابها: انتهاء مهلة الدفع (30 دقيقة من غير دفع)، إلغاء العميل، أو إلغاء المتجر.',
        'peak' => 'توزيع الطلبات غير الملغية على ساعات اليوم وأيام الأسبوع في الشهر المعروض — يساعد في تخطيط المندوبين والعروض.',
        'coupons' => 'استخدام كل كوبون في الشهر وتكلفته الفعلية (خصمه في الطلبات المتسلمة) مقابل إجمالي قيمة الطلبات اللي جهت بيه.',
        'idle' => 'متاجر شغالة (مش مقفولة) مفيهاش طلبات غير ملغية من المدة المختارة أو أكتر — دي اللي محتاجة متابعة قبل ما تهجر المنصة.',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final hasMonth = _type == 'items' || _type == 'cancellations' || _type == 'peak' || _type == 'coupons';
    final hasStore = _type == 'items' || _type == 'cancellations' || _type == 'peak';
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader('التقارير', actions: [
          if (hasStore)
            RestaurantPicker(
                restaurants: _rs,
                value: _rid,
                onChanged: (v) { _rid = v; _load(); }),
          IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, runSpacing: 4, children: [
            for (final t in _types)
              ChoiceChip(label: Text(t.$2), selected: _type == t.$1, onSelected: (_) => setState(() { _type = t.$1; _load(); })),
          ]),
        ),
        if (hasMonth)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: _monthNav()),
        if (_type == 'idle')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(spacing: 8, children: [
              for (final d in [7, 14, 30])
                ChoiceChip(label: Text('آخر $d يوم'), selected: _days == d, onSelected: (_) => setState(() { _days = d; _load(); })),
            ]),
          ),
        Expanded(
          child: Loader<Map<String, dynamic>>(
            future: _f,
            onRetry: _load,
            builder: (d) => ListView(padding: pagePad(context, top: 8), children: [
              DSection(_types.firstWhere((t) => t.$1 == _type).$2, Icons.bar_chart_outlined, [
                if (_type == 'items') ..._itemsReport(d),
                if (_type == 'platform') ..._platformReport(d),
                if (_type == 'cancellations') ..._cancelReport(d),
                if (_type == 'peak') ..._peakReport(d),
                if (_type == 'coupons') ..._couponReport(d),
                if (_type == 'idle') ..._idleReport(d),
              ], hint: _hint),
            ]),
          ),
        ),
      ]),
    );
  }
}
