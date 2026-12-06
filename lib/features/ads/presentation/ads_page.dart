import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';
import '../data/ads_api.dart';

/// الإعلانات: المتاجر المميزة. البلوك هو المنتج الوحيد — مفيش مستويات ومفيش سعر تانى.
/// كل الأرقام من السيرفر: إجمالى الحملة، المتبقى، رصيد المتجر. الشاشة مش بتحسب فلوس بنفسها.
/// التحصيل بيطلب مبلغ ومرجع إجبارى، والاسترداد بيورى المتبقى ويمنع أى مبلغ أكبر منه.
class AdsPage extends StatefulWidget {
  const AdsPage({super.key});
  @override
  State<AdsPage> createState() => _AdsPageState();
}

class _AdsPageState extends State<AdsPage> with SingleTickerProviderStateMixin {
  late final TabController _t = TabController(length: 3, vsync: this);
  List<Map<String, dynamic>> _stores = [];
  List<Map<String, dynamic>> _cats = [];

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (mounted) setState(() => _stores = r);
    }).catchError((_) {});
    Api.i.list('food-categories').then((r) {
      if (mounted) setState(() => _cats = r);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  String _money(dynamic v) {
    if (v == null) return '-';
    final n = numOf(v);
    return '${n.toStringAsFixed(0)} ج.م';
  }

  String _status(String s) {
    switch (s) {
      case 'active':
        return 'شغالة';
      case 'pending':
        return 'مستنية تحصيل';
      case 'finished':
        return 'خلصت';
      case 'refunded':
        return 'مستردة';
      case 'cancelled':
        return 'ملغية';
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _t,
          tabs: const [Tab(text: 'الحملات'), Tab(text: 'الدفتر'), Tab(text: 'الإعدادات')],
        ),
        Expanded(
          child: TabBarView(
            controller: _t,
            children: [_campaigns(), _ledgerTab(), _settings()],
          ),
        ),
      ],
    );
  }

  // ---------------- الحملات ----------------
  Widget _campaigns() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _newCampaign(),
                icon: const Icon(Icons.add),
                label: const Text('حملة جديدة'),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: AdsApi.i.campaigns(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text(errText(snap.error)));
              }
              final l = snap.data ?? const [];
              if (l.isEmpty) {
                return const Center(child: Text('مفيش حملات لسه'));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                itemCount: l.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _campaignCard(l[i]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _campaignCard(Map<String, dynamic> c) {
    final name = '${c['restaurant_name'] ?? '-'}';
    final cat = '${c['category_name'] ?? '-'}';
    final status = '${c['status'] ?? ''}';
    final remaining = c['campaign_balance'];
    final total = c['total_amount'];
    final days = '${c['days_used'] ?? 0}/${c['days_purchased'] ?? 0}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                Chip(label: Text(_status(status))),
              ],
            ),
            const SizedBox(height: 4),
            Text('$cat  •  أيام: $days'),
            const SizedBox(height: 4),
            Text('الإجمالى: ${_money(total)}   المتبقى: ${_money(remaining)}'),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(onPressed: () => _fund(c), child: const Text('تحصيل')),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: () => _refund(c), child: const Text('استرداد')),
                const SizedBox(width: 8),
                TextButton(onPressed: () => _ledgerSheet(c), child: const Text('الدفتر')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- تحصيل ----------------
  Future<void> _fund(Map<String, dynamic> c) async {
    final total = numOf(c['total_amount']);
    final remaining = numOf(c['campaign_balance']);
    final amount = TextEditingController(text: remaining > 0 ? remaining.toStringAsFixed(0) : total.toStringAsFixed(0));
    final ref = TextEditingController();
    final paidOn = TextEditingController();
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('تأكيد تحصيل'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(alignment: Alignment.centerRight, child: Text('إجمالى الحملة: ${_money(total)}')),
              Align(alignment: Alignment.centerRight, child: Text('المتبقى قبل القيد: ${_money(remaining)}')),
              const SizedBox(height: 12),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'المبلغ المحصّل'),
              ),
              TextField(
                controller: ref,
                decoration: const InputDecoration(labelText: 'المرجع (رقم التحويل أو الإيصال) — إجبارى'),
              ),
              TextField(
                controller: paidOn,
                decoration: const InputDecoration(labelText: 'تاريخ التحصيل (اختيارى) YYYY-MM-DD'),
              ),
              if (err != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(err!, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (ref.text.trim().isEmpty) {
                  setLocal(() => err = 'المرجع إجبارى — مفيش تحصيل من غيره');
                  return;
                }
                if (num.tryParse(amount.text.trim()) == null) {
                  setLocal(() => err = 'اكتب مبلغ صحيح');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('تأكيد'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await AdsApi.i.fund(
        campaignId: '${c['id']}',
        amount: num.parse(amount.text.trim()),
        ref: ref.text.trim(),
        paidOn: paidOn.text.trim().isEmpty ? null : paidOn.text.trim(),
      );
      if (!mounted) return;
      toast(context, 'اتسجل التحصيل');
      setState(() {});
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  // ---------------- استرداد ----------------
  Future<void> _refund(Map<String, dynamic> c) async {
    final remaining = numOf(c['campaign_balance']);
    final amount = TextEditingController();
    final ref = TextEditingController();
    final reason = TextEditingController();
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('استرداد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(alignment: Alignment.centerRight, child: Text('المتبقى فى الحملة: ${_money(remaining)}')),
              const SizedBox(height: 12),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'مبلغ الاسترداد'),
              ),
              TextField(
                controller: ref,
                decoration: const InputDecoration(labelText: 'المرجع — إجبارى'),
              ),
              TextField(
                controller: reason,
                decoration: const InputDecoration(labelText: 'السبب — إجبارى'),
              ),
              if (err != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(err!, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                final v = num.tryParse(amount.text.trim());
                if (v == null || v <= 0) {
                  setLocal(() => err = 'اكتب مبلغ صحيح');
                  return;
                }
                if (v > remaining) {
                  setLocal(() => err = 'المبلغ أكبر من المتبقى (${_money(remaining)})');
                  return;
                }
                if (ref.text.trim().isEmpty || reason.text.trim().isEmpty) {
                  setLocal(() => err = 'المرجع والسبب إجباريين');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('تأكيد'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await AdsApi.i.refund(
        campaignId: '${c['id']}',
        amount: num.parse(amount.text.trim()),
        ref: ref.text.trim(),
        reason: reason.text.trim(),
      );
      if (!mounted) return;
      toast(context, 'اتسجل الاسترداد');
      setState(() {});
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  // ---------------- حملة جديدة ----------------
  Future<void> _newCampaign() async {
    if (_stores.isEmpty || _cats.isEmpty) {
      toast(context, 'لسه بيحمّل المتاجر والتصنيفات', error: true);
      return;
    }
    String? rid;
    String? cid;
    final days = TextEditingController(text: '3');
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('حملة جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: rid,
                decoration: const InputDecoration(labelText: 'المتجر'),
                items: _stores
                    .map((s) => DropdownMenuItem<String>(value: '${s['id']}', child: Text('${s['name'] ?? '-'}')))
                    .toList(),
                onChanged: (v) => setLocal(() => rid = v),
              ),
              DropdownButtonFormField<String>(
                value: cid,
                decoration: const InputDecoration(labelText: 'التصنيف'),
                items: _cats
                    .map((s) => DropdownMenuItem<String>(
                          value: '${s['id']}',
                          child: Text('${s['name_ar'] ?? s['name'] ?? '-'}'),
                        ))
                    .toList(),
                onChanged: (v) => setLocal(() => cid = v),
              ),
              TextField(
                controller: days,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'عدد الأيام'),
              ),
              if (err != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(err!, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (rid == null || cid == null) {
                  setLocal(() => err = 'اختار المتجر والتصنيف');
                  return;
                }
                if (num.tryParse(days.text.trim()) == null) {
                  setLocal(() => err = 'اكتب عدد أيام صحيح');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('إنشاء'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await AdsApi.i.createCampaign(restaurantId: rid!, categoryId: cid!, days: num.parse(days.text.trim()).toInt());
      if (!mounted) return;
      toast(context, 'اتعملت الحملة');
      setState(() {});
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  // ---------------- الدفتر ----------------
  Widget _ledgerTab() {
    return FutureBuilder(
      future: AdsApi.i.ledger(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text(errText(snap.error)));
        final l = snap.data?.entries ?? const <Map<String, dynamic>>[];
        if (l.isEmpty) return const Center(child: Text('الدفتر فاضى'));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: l.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final e = l[i];
            return ListTile(
              dense: true,
              title: Text('${e['kind'] ?? ''}  ${_money(e['amount'])}'),
              subtitle: Text('${e['ref'] ?? ''}  ${e['reason'] ?? ''}'),
              trailing: Text(dOnly(e['created_at'])),
            );
          },
        );
      },
    );
  }

  Future<void> _ledgerSheet(Map<String, dynamic> c) async {
    List<Map<String, dynamic>> entries = [];
    num? balance;
    try {
      final r = await AdsApi.i.ledger(campaignId: '${c['id']}');
      entries = r.entries;
      balance = r.balance;
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return;
    }
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('دفتر الحملة — ${c['restaurant_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (balance != null) Text('رصيد المتجر: ${_money(balance)}'),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: entries.isEmpty
                  ? const Center(child: Text('مفيش قيود'))
                  : ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final e = entries[i];
                        return ListTile(
                          dense: true,
                          title: Text('${e['kind'] ?? ''}  ${_money(e['amount'])}'),
                          subtitle: Text('${e['ref'] ?? ''}  ${e['reason'] ?? ''}'),
                          trailing: Text(dOnly(e['created_at'])),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- الإعدادات ----------------
  Widget _settings() {
    return FutureBuilder(
      future: AdsApi.i.config(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text(errText(snap.error)));
        final c = snap.data ?? const <String, dynamic>{};
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                title: const Text('سعر اليوم'),
                trailing: Text(_money(c['daily_price'])),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('أقل عدد أيام للحملة'),
                trailing: Text('${c['min_days'] ?? '-'}'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('متاجر عندها سعر خاص'),
                trailing: Text('${c['stores_with_own_price'] ?? 0}'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('تعديل السعر العام من شاشة الإعدادات، والسعر الخاص من كارت المتجر.'),
            ),
          ],
        );
      },
    );
  }
}
