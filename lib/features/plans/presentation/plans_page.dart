import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import 'billing_labels.dart';
import 'plan_form.dart';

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
    final ok = await showDialog<bool>(context: context, builder: (_) => PlanForm(p));
    if (ok == true) _load();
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
      PageHeader(kPlansTitle, actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh)),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text(kPlanNewLegacy)),
      ]),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: HelpText(kPlansPageTip),
      ),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (ps) => ps.isEmpty
              ? emptyPage(kPlansEmpty)
              : ListView(padding: pagePad(context, top: 16), children: [
                  for (final p in ps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ResTile(
                          title: Text('${p['name']}  •  ${kBillingTypes[p['billing_type']] ?? ''}${p['is_active'] == true ? '' : kStoppedSuffix}'),
                          subtitle: Text(planTerms(p)),
                          leading: Icon(Icons.workspace_premium,
                              color: p['is_active'] == true ? kBrand : Colors.grey),
                          actions: [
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
