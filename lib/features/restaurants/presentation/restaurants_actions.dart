part of 'restaurants_page.dart';

extension on _RestaurantsPageState {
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
        ok: kArchive);
    if (!yes) return;
    try {
      await Api.i.post('restaurants/${r['id']}/archive', {});
      if (mounted) toast(context, kArchived);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _restore(Map<String, dynamic> r) async {
    final yes = await confirmDialog(context, 'استرجاع "${r['name']}"؟ هيرجع يظهر للعملاء تاني.', ok: kRestore);
    if (!yes) return;
    try {
      await Api.i.post('restaurants/${r['id']}/restore', {});
      if (mounted) toast(context, kRestored);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _hardDelete(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'حذف "${r['name']}" نهائي؟ الحذف النهائي للمتاجر اللي لسه مفيش عليها طلبات أو اشتراكات بس. ' +
        kArchiveSafeTip,
        ok: kDeletePermanently);
    if (!yes) return;
    try {
      await Api.i.remove('restaurants', r['id'] as String);
      if (mounted) toast(context, kDeleteDone);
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
            const Text(kStoreCodeOnceTip,
                style: TextStyle(color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: () => copyText(c, code), child: const Text(kCopy)),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text(kDone)),
          ],
        ),
      );
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _rotateReception(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'هيتولد كود استقبال جديد لمتجر "${r['name']}" والكود القديم هيبطل. ' +
        kStoreDeactivateConfirm);
    if (!yes) return;
    try {
      final code = await Api.i.rotateReceptionCode(r['id'] as String);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('كود استقبال ${r['name']}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            SelectableText(code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            const Text(kReceptionCodeOnceTip,
                style: TextStyle(color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: () => copyText(c, code), child: const Text(kCopy)),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text(kDone)),
          ],
        ),
      );
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  /// كود لوحة التاجر: بيظهر مرة واحدة بس، والقديم بيبطل (والجلسة المفتوحة
  /// على اللوحة بتتقفل).
  Future<void> _rotateMerchant(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
        context,
        'هيتولد كود لوحة تاجر جديد لمتجر "${r['name']}" والكود القديم هيبطل ' +
            'والجلسة المفتوحة على اللوحة هتتقفل. تكمل؟',
        ok: kNewCode);
    if (!yes) return;
    try {
      final code = await Api.i.rotateMerchantCode(r['id'] as String);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('كود لوحة تاجر ${r['name']}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            SelectableText(code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            const Text(kMerchantCodeOnceTip, style: TextStyle(color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: () => copyText(c, code), child: const Text(kCopy)),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text(kDone)),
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
}
