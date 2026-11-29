import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key});
  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  Future<List<Map<String, dynamic>>>? _f;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.list('plans'));

  Future<void> _edit(Map<String, dynamic>? p) async {
    final name = TextEditingController(text: p?['name'] as String? ?? '');
    final desc = TextEditingController(text: p?['description'] as String? ?? '');
    final price = TextEditingController(text: p == null ? '0' : '${numOf(p['monthly_price'])}');
    bool active = p?['is_active'] != false;
    final ok = await showDialogChecked(
      () => (name.text.trim().isEmpty || num.tryParse(price.text.trim()) == null || num.parse(price.text.trim()) < 0) ? 'الاسم والسعر مطلوبين' : null,
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(p == null ? 'خطة جديدة' : 'تعديل الخطة'),
          content: SizedBox(
            width: 380,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الخطة')),
              TextField(controller: desc, decoration: const InputDecoration(labelText: 'وصف')),
              TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'السعر الشهري (ج.م)')),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('مفعّلة'),
                  value: active,
                  onChanged: (v) => set(() => active = v)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final pr = num.tryParse(price.text.trim());
    if (name.text.trim().isEmpty || pr == null || pr < 0) {
      if (mounted) toast(context, 'الاسم والسعر مطلوبين', error: true);
      return;
    }
    final body = {
      'name': name.text.trim(),
      'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
      'monthly_price': pr,
      'is_active': active,
    };
    try {
      if (p == null) {
        await Api.i.create('plans', body);
      } else {
        await Api.i.update('plans', p['id'] as String, body);
      }
      _load();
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
      PageHeader('الخطط', actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh)),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text('خطة جديدة')),
      ]),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text('اشتراك كل مطعم (المدة وتاريخ النهاية) بيتظبط من صفحة المطاعم > الاشتراك.',
            style: TextStyle(color: Colors.grey)),
      ),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (ps) => ps.isEmpty
              ? emptyPage('مفيش خطط')
              : ListView(padding: pagePad(context, top: 16), children: [
                  for (final p in ps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ResTile(
                          title: Text('${p['name']}'),
                          subtitle: Text('${p['description'] ?? ''}'),
                          leading: Icon(Icons.workspace_premium,
                              color: p['is_active'] == true ? kBrand : Colors.grey),
                          actions: [
                            Text('${money(p['monthly_price'])} / شهر',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(onPressed: () => _edit(p), icon: const Icon(Icons.edit_outlined)),
                          ],
                        ),
                      ),
                    ),
                ]),
        ),
      ),
    ]),
    );
  }
}
