import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/financial_settings.dart';
import '../domain/financial_settings_repo.dart';

/// الإعدادات المالية: كل رقم مالي في اللوحة في مكان واحد.
///
/// كل صف بيقول مفتاحه في `platform_settings` والشاشة اللي بتملكه، وزرار «تعديل»
/// بيوديك عليها. مفتاح واحد بيتكتب من مكان واحد بس: الأرقام اللي ليها شاشة
/// بتتعدّل من شاشتها، والخمسة اللي ملهاش شاشة بتتعدّل هنا من كارت واحد.
class FinancialSettingsPage extends StatefulWidget {
  const FinancialSettingsPage({
    super.key,
    required this.onOpen,
    this.repo = const ApiFinancialSettingsRepo(),
  });

  /// بيودّي على شاشة المفتاح، بالمسار (`settings` / `ads-prices` / ...).
  final void Function(String path) onOpen;
  final FinancialSettingsRepo repo;

  @override
  State<FinancialSettingsPage> createState() => _FinancialSettingsPageState();
}

class _FinancialSettingsPageState extends State<FinancialSettingsPage> {
  late Future<FinancialSettingsSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repo.load();
  }

  void _reload() => setState(() {
        _future = widget.repo.load();
      });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(kNavFinancialSettings, actions: [
        IconButton(onPressed: _reload, tooltip: kRefresh, icon: const Icon(AppIcons.refresh)),
      ]),
      Expanded(
        child: Loader<FinancialSettingsSnapshot>(
          future: _future,
          onRetry: _reload,
          builder: (s) => ListView(padding: pagePad(context, top: 16), children: [
            _noteCard(),
            _editCard(s),
            for (final sec in s.sections) _sectionCard(context, sec),
            const SizedBox(height: AppSpacing.xl),
          ]),
        ),
      ),
    ]);
  }

  Widget _noteCard() => Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(AppIcons.info, size: 18, color: kInkSoft),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(kFinNote,
                  style: const TextStyle(fontSize: AppText.sizeXs, height: 1.6, color: kInkSoft)),
            ),
          ]),
        ),
      );

  Widget _sectionCard(BuildContext context, FinSection sec) => Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(sec.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeMd)),
              ),
              if (sec.ownerPath != null)
                TextButton(
                  onPressed: () => widget.onOpen(sec.ownerPath!),
                  // اسم الشاشة المالكة بيتكتب بس لما يختلف عن عنوان المجموعة،
                  // عشان ما نكررش نفس العنوان مرتين في نفس الكارت.
                  child: Text(_ownerName(sec.ownerPath!) == sec.title
                      ? kFinGoEdit
                      : '$kFinGoEdit · ${_ownerName(sec.ownerPath!)}'),
                ),
            ]),
            const SizedBox(height: AppSpacing.xs),
            Text(sec.tip,
                style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
            const Divider(height: AppSpacing.xl),
            for (final row in sec.rows) _row(context, row),
          ]),
        ),
      );

  Widget _row(BuildContext context, FinRow row) {
    final label = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(row.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: AppText.sizeSm)),
      const SizedBox(height: 2),
      Text(row.key,
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
      if (row.note != null) ...[
        const SizedBox(height: 2),
        Text(row.note!,
            style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft, height: 1.4)),
      ],
    ]);

    final value = Text(row.value,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeSm));

    // الشاشة قراءة بس: مفيش أيقونة تعديل جنب الصف — القلم كان بيوعد بتعديل
    // مش موجود هنا. الروابط بقت على مستوى المجموعة وبنص «روح للتعديل».
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: isNarrow(context)
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              label,
              const SizedBox(height: AppSpacing.xs),
              Align(alignment: AlignmentDirectional.centerStart, child: value),
            ])
          : Row(children: [
              Expanded(flex: 6, child: label),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 4, child: Align(alignment: AlignmentDirectional.centerEnd, child: value)),
            ]),
    );
  }

  /// المفاتيح اللي ملهاش شاشة تحرير غير دي (`ownerPath = null` في
  /// `buildFinancialSettings`). أي مفتاح جديد بيدخل هنا لازم يكون مسموح في
  /// whitelist الـ`PUT admin/settings`، وإلا السيرفر بيرد 400 UNKNOWN_SETTING بالاسم.
  static const _editableKeys = <String>[
    'ads.daily_price',
    'ads.min_days',
    'ads.block_title',
    'courier_pay_max_km',
    'courier_pay_missing_km',
  ];

  FinRow _rowOf(FinancialSettingsSnapshot s, String key) =>
      s.sections.expand((x) => x.rows).firstWhere((r) => r.key == key);

  Widget _editCard(FinancialSettingsSnapshot s) => Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(kFinEditCardTitle,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeMd)),
            const SizedBox(height: AppSpacing.xs),
            Text(kFinEditCardTip,
                style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
            const Divider(height: AppSpacing.xl),
            for (final k in _editableKeys)
              _FinField(
                  key: ValueKey(k), row: _rowOf(s, k), initial: s.vals[k] ?? '', onSave: _save),
          ]),
        ),
      );

  /// تحقق قبل أي PUT: مفيش سالب، وعدد الأيام ١ على الأقل، وأقصى مسافة أكبر من
  /// صفر. القيمة بتتبعت نص زي ما `platform_settings.value` بيستنى.
  Future<String?> _save(String key, String raw) async {
    final t = raw.trim();
    if (key == 'ads.block_title') {
      if (t.length > 60) return kFinErrTitleLong;
    } else {
      final n = num.tryParse(t);
      if (n == null) return kFinErrNumber;
      if (n < 0) return kFinErrNegative;
      if (key == 'ads.min_days' && (n != n.roundToDouble() || n < 1)) return kFinErrMinDays;
      if (key == 'courier_pay_max_km' && n <= 0) return kFinErrMaxKm;
    }
    try {
      await widget.repo.save({key: t});
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return '$e';
    }
    if (!mounted) return null;
    toast(context, kSaved);
    _reload();
    return null;
  }

  /// اسم الشاشة اللي بتملك المفتاح زي ما هو في القايمة الجانبية.
  String _ownerName(String path) => switch (path) {
        'settings' => kNavCustomerFees,
        'ads-prices' => kNavAdsPrices,
        'customer-delivery' => kNavCustomerDelivery,
        'courier-pay' => kNavCourierPay,
        _ => path,
      };
}

/// حقل رقم واحد في كارت «أرقام ملهاش شاشة تانية»: القيمة الحالية في الحقل،
/// والخطأ بيتكتب تحت الحقل نفسه مش توست عائم، عشان الأدمن يشوفه جنب الرقم
/// اللي كتبه ويعرف يصلّحه.
class _FinField extends StatefulWidget {
  const _FinField({super.key, required this.row, required this.initial, required this.onSave});

  final FinRow row;
  final String initial;
  final Future<String?> Function(String key, String raw) onSave;

  @override
  State<_FinField> createState() => _FinFieldState();
}

class _FinFieldState extends State<_FinField> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    final err = await widget.onSave(widget.row.key, _c.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _err = err;
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.row.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(widget.row.key,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
              ]),
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: AppSizes.colMd,
              child: TextField(
                controller: _c,
                enabled: !_busy,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(isDense: true),
                onSubmitted: (_) => _save(),
              ),
            ),
            IconButton(
              onPressed: _busy ? null : _save,
              icon: _busy
                  ? const AppSpinner(size: AppSizes.spinnerMd)
                  : const Icon(Icons.check_circle_outline),
              tooltip: kSave,
            ),
          ]),
          if (_err != null) ...[
            const SizedBox(height: 2),
            Text(_err!, style: const TextStyle(fontSize: AppText.sizeXs, color: kDanger)),
          ],
        ]),
      );
}
