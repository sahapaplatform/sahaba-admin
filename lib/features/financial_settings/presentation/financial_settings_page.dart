import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/financial_settings.dart';
import '../domain/financial_settings_repo.dart';

/// الإعدادات المالية: كل رقم مالي في اللوحة في مكان واحد — قراءة بس.
///
/// قرار ٧ ديسمبر ٢١:٠٣: الشاشة دي **ممنوع** تعمل PUT. كل صف بيقول مفتاحه في
/// `platform_settings` والشاشة اللي بتملكه، وزرار «تعديل» بيوديك عليها.
/// السبب: مفتاح واحد بيتكتب من مكانين = مصدرين للحقيقة وسجل تغييرات ملخبط.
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

  void _reload() => setState(() => _future = widget.repo.load());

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
              child: Text(kFinReadOnlyNote,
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
                      ? kEdit
                      : '$kEdit · ${_ownerName(sec.ownerPath!)}'),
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

    final edit = row.ownerPath == null
        ? const SizedBox.shrink()
        : IconButton(
            onPressed: () => widget.onOpen(row.ownerPath!),
            tooltip: kEdit,
            icon: const Icon(AppIcons.edit, size: 18),
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: isNarrow(context)
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              label,
              const SizedBox(height: AppSpacing.xs),
              Row(children: [Expanded(child: value), edit]),
            ])
          : Row(children: [
              Expanded(flex: 6, child: label),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 4, child: Align(alignment: AlignmentDirectional.centerEnd, child: value)),
              SizedBox(width: 44, child: edit),
            ]),
    );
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
