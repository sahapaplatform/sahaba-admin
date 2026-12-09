part of 'restaurants_page.dart';

extension on _RestaurantsPageState {
  Future<void> _edit(Map<String, dynamic>? r) async {
    final d = _cache;
    if (d == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => RestaurantForm(r, d),
    );
    if (ok == true) _load();
  }

  Future<void> _hours(Map<String, dynamic> r) async {
    List<Map<String, dynamic>> hours;
    try {
      hours = await _cubit.hours(r['id'] as String);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return;
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => RestaurantHoursForm(r, hours),
    );
    if (ok == true) _load();
  }

  Future<void> _archive(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
      context,
      'أرشفة "${r['name']}"؟ هيتشال من الموقع ومن اختيارات العملاء، وبياناته وطلباته بتفضل محفوظة وتقدر ترجعه في أي وقت.',
      ok: kArchive,
    );
    if (!yes) return;
    try {
      await _cubit.archive(r['id'] as String);
      if (mounted) toast(context, kArchived);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _restore(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
      context,
      'استرجاع "${r['name']}"؟ هيرجع يظهر للعملاء تاني.',
      ok: kRestore,
    );
    if (!yes) return;
    try {
      await _cubit.restore(r['id'] as String);
      if (mounted) toast(context, kRestored);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _hardDelete(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
      context,
      'حذف "${r['name']}" نهائي؟ الحذف النهائي للمتاجر اللي لسه مفيش عليها طلبات أو اشتراكات بس. $kArchiveSafeTip',
      ok: kDeletePermanently,
    );
    if (!yes) return;
    try {
      await _cubit.hardDelete(r['id'] as String);
      if (mounted) toast(context, kDeleteDone);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _sub(RestaurantsData d, Map<String, dynamic> r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => RestaurantSubForm(d.plans, r, d.subOf(r['id'] as String)),
    );
    if (ok == true) _load();
  }

  Future<void> _rotateReception(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
      context,
      'هيتولد كود استقبال جديد لمتجر "${r['name']}" والكود القديم هيبطل. $kStoreDeactivateConfirm',
    );
    if (!yes) return;
    try {
      final code = await _cubit.rotateReceptionCode(r['id'] as String);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => FormDialog(
title: 'كود استقبال ${r['name']}',
cancelLabel: kCopy,
onCancel: () => copyText(c, code),
confirmLabel: kDone,
onConfirm: () => Navigator.pop(c),
child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(
                code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: AppText.size2xl,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                kReceptionCodeOnceTip,
                style: TextStyle(color: kInkMuted),
              ),
            ],
          )),
      );
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  /// كود لوحة التاجر: بيظهر مرة واحدة بس، والقديم بيبطل (والجلسة المفتوحة
  /// على اللوحة بتتقفل).
  /// إصدار أكواد لمتجر ناقصه كود (صف 819b): الرد بيجيب الكودين مرة واحدة،
  /// و409 CODE_ALREADY_SET معناها إن المتجر عنده كود بالفعل — مفيش تدوير.
  Future<void> _issueCodes(Map<String, dynamic> r) async {
    Map<String, dynamic> codes;
    try {
      codes = await _cubit.issueCodes(r['id'] as String);
    } catch (e) {
      if (!mounted) return;
      final conflict = e is ApiException && (e.code == 'CODE_ALREADY_SET' || e.status == 409);
      toast(context, conflict ? kIssueCodesConflict : errText(e), error: true);
      return;
    }
    if (!mounted) return;
    final merchant = '${codes['merchant_code'] ?? ''}';
    final reception = '${codes['reception_code'] ?? ''}';
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => IssuedCodesDialog(
        storeName: '${r['name'] ?? ''}',
        merchantCode: merchant,
        receptionCode: reception,
      ),
    );
    if (mounted) _load();
  }

  Future<void> _rotateMerchant(Map<String, dynamic> r) async {
    final yes = await confirmDialog(
      context,
      'هيتولد كود لوحة تاجر جديد لمتجر "${r['name']}" والكود القديم هيبطل ' 'والجلسة المفتوحة على اللوحة هتتقفل. تكمل؟',
      ok: kNewCode,
    );
    if (!yes) return;
    try {
      final code = await _cubit.rotateMerchantCode(r['id'] as String);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => FormDialog(
title: 'كود لوحة تاجر ${r['name']}',
cancelLabel: kCopy,
onCancel: () => copyText(c, code),
confirmLabel: kDone,
onConfirm: () => Navigator.pop(c),
child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(
                code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: AppText.size2xl,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                kMerchantCodeOnceTip,
                style: TextStyle(color: kInkMuted),
              ),
            ],
          )),
      );
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Future<void> _reload() async {
    try {
      await _cubit.load(clearCache: true);
    } catch (_) {}
  }
}
