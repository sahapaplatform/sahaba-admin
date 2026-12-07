import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import 'courier_labels.dart';
import 'courier_ledger.dart';
import 'courier_location.dart';

/// شاشة "المناديب": تشغيل النظام، إضافة/تعديل/إيقاف مندوب، كود التفعيل، والعهدة والتسوية.
/// الداتا: GET/POST/PATCH admin/couriers، POST admin/couriers/:id/code، POST admin/courier-toggle.
class CouriersPage extends StatefulWidget {
  const CouriersPage({super.key});
  @override
  State<CouriersPage> createState() => _CouriersPageState();
}

class _CouriersPageState extends State<CouriersPage> {
  Future<dynamic>? _f;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.get('couriers'));

  Future<void> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _showCode(String name, String code) async {
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('كود تفعيل $name'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          SelectableText(code, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 4)),
          const SizedBox(height: 10),
          const Text(kCourierCodeOnceTip,
              textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(onPressed: () => copyText(c, code), child: const Text(kCopy)),
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text(kOk)),
        ],
      ),
    );
  }

  Future<void> _edit([Map<String, dynamic>? k]) async {
    final name = TextEditingController(text: '${k?['name'] ?? ''}');
    final phone = TextEditingController(text: '${k?['phone'] ?? ''}');
    final notes = TextEditingController(text: '${k?['notes'] ?? ''}');
    final email = TextEditingController(text: '${k?['email'] ?? ''}');
    final ok = await showDialogChecked(
      () => name.text.trim().isEmpty || phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 8 ? kCourierNamePhoneInvalid : null,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(k == null ? kCourierNew : kCourierEdit),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: name, decoration: const InputDecoration(labelText: kName)),
                TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: kCourierPhoneLabel)),
                TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: kCourierEmailLabel)),
                const SizedBox(height: 8),
                TextField(controller: notes, decoration: const InputDecoration(labelText: kNotesOptional)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kSave)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final body = {
      'name': name.text.trim(),
      'phone': phone.text.trim(),
      'notes': notes.text.trim(),
      'email': email.text.trim(),
    };
    await _guard(() async {
      if (k == null) {
        final j = await Api.i.post('couriers', body) as Map;
        if (mounted) await _showCode(name.text.trim(), '${j['activation_code']}');
      } else {
        await Api.i.patch('couriers/${k['id']}', body);
      }
    }, done: k == null ? null : kSaved);
  }

  Future<void> _newCode(Map<String, dynamic> k) async {
    if (!await confirmDialog(context, 'كود جديد لـ ${k['name']}؟ الكود القديم والجلسة الحالية هيتقفلوا ومحتاج يدخل بالكود الجديد.', ok: kNewCode)) return;
    await _guard(() async {
      final j = await Api.i.post('couriers/${k['id']}/code', {}) as Map;
      if (mounted) await _showCode('${k['name']}', '${j['activation_code']}');
    });
  }

  Future<void> _toggleActive(Map<String, dynamic> k) async {
    final on = k['is_active'] == true;
    if (on && !await confirmDialog(context, 'إيقاف ${k['name']}؟ مش هيستقبل طلبات جديدة. عهدته وتسويته تفضل زي ما هي.', ok: kAuditActionStop)) return;
    await _guard(() => Api.i.patch('couriers/${k['id']}', {'is_active': !on}), done: on ? kStoppedDone : kActivated);
  }

  Future<void> _setEnabled(bool v) async {
    if (v && !await confirmDialog(context, kCourierSystemEnableConfirm, ok: kRun)) return;
    await _guard(() async => Api.i.post('courier-toggle', {'enabled': v}), done: v ? kCourierSystemOn : kCourierSystemOff);
  }

  Widget _card(Map<String, dynamic> k) {
    final active = k['is_active'] == true;
    final bal = (k['balance'] as Map?)?.cast<String, dynamic>() ?? {};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('#${k['courier_number']}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.grey.shade600)),
            Text('${k['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text('${k['phone']}', style: TextStyle(color: Colors.grey.shade700)),
            _chip(active ? kEnabled : kSuspended, active ? Colors.green : Colors.red),
            if (active) _chip(k['is_available'] == true ? kAvailable : kUnavailable, k['is_available'] == true ? Colors.green : Colors.grey),
            if (k['current_order_id'] != null) _chip(kHasOrder, Colors.orange),
          ]),
          const SizedBox(height: 4),
          Text('طلبات مسلّمة: ${k['delivered_count'] ?? 0}   •   آخر موقع: ${k['last_location_at'] == null ? kNone : dt(k['last_location_at'])}',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
          if (bal.isNotEmpty) ...[const SizedBox(height: 10), BalanceBoxes(bal)],
          const SizedBox(height: 8),
          const Divider(height: 20),
          Row(children: [
            FilledButton.tonalIcon(
                onPressed: () async {
                  await showCourierLedger(context, k);
                  _load();
                },
                icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                label: const Text(kCashCustody)),
            if (k['current_order_id'] != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: OutlinedButton.icon(
                    onPressed: () => showCourierLocation(context, '${k['current_order_id']}'),
                    icon: const Icon(Icons.place_outlined, size: 18),
                    label: const Text(kHisLocation)),
              ),
            const Spacer(),
            PopupMenuButton<String>(
              tooltip: kMore,
              onSelected: (v) {
                if (v == 'edit') _edit(k);
                if (v == 'code') _newCode(k);
                if (v == 'toggle') _toggleActive(k);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text(kEditData)),
                const PopupMenuItem(value: 'code', child: Text(kNewActivationCode)),
                PopupMenuItem(value: 'toggle', child: Text(active ? kCourierStop : kCourierActivate)),
              ],
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _chip(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: c.withValues(alpha: .13), borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(kNavCouriers, actions: [
        SearchBox(hint: kCourierSearchHint, onChanged: (v) => setState(() => _q = v.trim())),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text(kCourierNew)),
      ]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final all = ((j as Map)['couriers'] as List).cast<Map<String, dynamic>>();
            final enabled = j['enabled'] == true;
            final rows = all.where((k) => _q.isEmpty || '${k['courier_number']} #${k['courier_number']} ${k['name']} ${k['phone']}'.contains(_q)).toList();
            return ListView(padding: pagePad(context, top: 8), children: [
              Card(
                child: SwitchListTile(
                  value: enabled,
                  onChanged: _setEnabled,
                  title: Row(children: [
                    const Text(kCourierSystemEnable, style: TextStyle(fontWeight: FontWeight.w800)),
                    infoTip(kCourierSystemTip),
                  ]),
                  subtitle: Text(enabled ? kOn : kDisabled),
                ),
              ),
              if (rows.isEmpty) emptyState(all.isEmpty ? kCouriersEmptyAdd : kNoResults),
              for (final k in rows) _card(k),
            ]);
          },
        ),
      ),
    ]);
  }
}
