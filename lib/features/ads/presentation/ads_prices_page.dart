import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/ads_prices_repo.dart';
import '../state/ads_prices_cubit.dart';

/// أسعار الإعلانات (٧ ديسمبر ٢٠٢٦): السعر اليومى لكل تصنيف، وسعر حملة «كل التصنيفات»،
/// والاتنين بيتعدلوا من هنا فى مكانهم. التصنيف اللى مفيش له سعر بيرجع للسعر العام.
/// الويدجت بيرسم AdsPricesState بس، والنداءات كلها فى AdsPricesCubit.
class AdsPricesPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final AdsPricesRepo? repo;
  const AdsPricesPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AdsPricesCubit(repo: repo),
    child: const _AdsPricesView(),
  );
}

class _AdsPricesView extends StatelessWidget {
  const _AdsPricesView();

  Future<void> _run(BuildContext context, Future<(String, bool)> Function() save) async {
    final (msg, isError) = await save();
    if (!context.mounted || msg.isEmpty) return;
    toast(context, msg, error: isError);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AdsPricesCubit>();
    return PullToRefresh(
      onRefresh: () async => cubit.reload(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(kNavAdsPrices, actions: [
          IconButton(onPressed: cubit.reload, icon: const Icon(Icons.refresh), tooltip: kRefresh),
        ]),
        Expanded(
          child: Loader<Map<String, dynamic>>(
            future: cubit.state.future,
            onRetry: cubit.load,
            builder: (cfg) {
              final cats = ((cfg['categories'] as List?) ?? const []).cast<Map<String, dynamic>>();
              final all = numOrNull(cfg['all_daily_price']);
              final general = numOrNull(cfg['daily_price']);
              // الشكل الجديد من v244: daily_price هو السعر الفعّال (سعر التصنيف لو
              // موجود وإلا السعر العام)، وhas_own_price بيقول هل ليه سعر خاص.
              // بنقرا الاتنين الشكلين عشان الشاشة تفضل شغالة لو الـAPI رجّع القديم.
              String catId(Map<String, dynamic> c) => '${c['category_id'] ?? c['id'] ?? ''}';
              bool own(Map<String, dynamic> c) =>
                  c['has_own_price'] == true ||
                  (c['has_own_price'] == null &&
                      numOrNull(c['daily_price']) != null &&
                      numOrNull(c['effective_price']) == null);
              // الـAPI بيرجّع الأسعار نص ("15.00") في بعض الردود، والقيمة الفاضية
              // معناها «مفيش سعر». numOrNull بتقرا الشكلين، والترتيب: الفعّال الأول.
              num? effective(Map<String, dynamic> c) =>
                  numOrNull(c['effective_price']) ?? numOrNull(c['daily_price']);
              return ListView(padding: pagePad(context, top: 16), children: [
                DSection(kAdsPricesTitle, Icons.sell_outlined, [
                  _PriceRow(
                    key: const ValueKey('all'),
                    title: kAdsAllCategories,
                    subtitle: [
                      kAdsAllPriceHint,
                      if (general != null) '$kAdsGeneralPrice: ${money(general)}',
                      if (cfg['min_days'] != null) '$kAdsMinDays: ${cfg['min_days']}',
                    ].join('  •  '),
                    initial: all == null ? '' : numText(all),
                    hint: kAdsPriceEmptyHint,
                    busy: cubit.state.savingId == 'all',
                    onSave: (raw) => _run(context, () => cubit.saveAll(raw)),
                  ),
                  if (cats.isEmpty)
                    emptyState(kAdsNoCategories)
                  else
                    for (final c in cats)
                      _PriceRow(
                        key: ValueKey('${catId(c)}:${effective(c)}:${own(c)}'),
                        title: '${c['name_ar'] ?? ''}',
                        subtitle: '${own(c) ? kAdsOwnPrice : kAdsFallsBack}  •  '
                            '$kAdsEffective: ${effective(c) == null ? kAdsFallsBack : money(effective(c))}',
                        initial: own(c) && effective(c) != null ? numText(effective(c)!) : '',
                        hint: kAdsFallsBack,
                        busy: cubit.state.savingId == catId(c),
                        onSave: (raw) => _run(context, () => cubit.saveCategory(c, raw)),
                      ),
                ], hint: kAdsPricesTip),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

/// صف سعر واحد: الاسم والسعر الفعّال، وخانة السعر بتتحفظ فى مكانها (Enter أو زرار الحفظ).
/// الكونترولر بيفضل فى الويدجت زى باقى الشاشات.
class _PriceRow extends StatefulWidget {
  final String title;
  final String subtitle;
  final String initial;
  final String hint;
  final bool busy;
  final void Function(String raw) onSave;
  const _PriceRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.hint,
    required this.busy,
    required this.onSave,
  });

  @override
  State<_PriceRow> createState() => _PriceRowState();
}

class _PriceRowState extends State<_PriceRow> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.xs),
          Text(widget.subtitle, style: TextStyle(fontSize: AppText.sizeXs, height: 1.4, color: kInkSoft)),
        ]),
      ),
      const SizedBox(width: AppSpacing.md),
      SizedBox(
        // 110px كانت بتقص الرقم («٥» بيبان مقصوص) مع إن الوحدة جنبه.
        width: AppSizes.colMd,
        child: TextField(
          controller: _c,
          enabled: !widget.busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          decoration: InputDecoration(isDense: true, hintText: widget.hint, suffixText: kAdsPerDay),
          onSubmitted: (_) => widget.onSave(_c.text),
        ),
      ),
      IconButton(
        onPressed: widget.busy ? null : () => widget.onSave(_c.text),
        icon: widget.busy
            ? const AppSpinner(size: AppSizes.spinnerMd)
            : const Icon(Icons.check_circle_outline),
        tooltip: kSave,
      ),
    ]),
  );
}
