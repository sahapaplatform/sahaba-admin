import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/courier_pay_repo.dart';
import '../state/courier_pay_cubit.dart';
import 'pay_row.dart';

/// شاشة "أجر المندوب": أجر كل طلب من ٥ أجزاء، افتراضي لكل المحافظات + تجاوز لمحافظات معينة.
/// الأجزاء: سعر كيلو مسافة المندوب ← المتجر، رسم الاستلام، سعر كيلو المتجر ← العميل، رسم التوصيل، سعر الأوردر.
/// الداتا: GET/PUT admin/courier-pay (جدول platform_settings، المفتاح courier_pay:default أو `courier_pay:<id المحافظة>`) + GET admin/governorates.
/// الويدجت بيرسم CourierPayState بس، والنداءات كلها فى CourierPayCubit.
class CourierPayPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final CourierPayRepo? repo;
  const CourierPayPage({this.repo, super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CourierPayCubit(repo: repo),
    child: const _CourierPayView(),
  );
}

class _CourierPayView extends StatefulWidget {
  const _CourierPayView();
  @override
  State<_CourierPayView> createState() => _CourierPayViewState();
}

class _CourierPayViewState extends State<_CourierPayView> {
  /// الـcontrollers بتفضل فى الشاشة، ومربوطة بصفوف الكيوبت بالمفتاح.
  final Map<int, PayRow> _ctrls = {};
  PayRow? _def;
  /// صفوف الاستثناءات: الافتراضي + صف لكل محافظة ليها استثناء.
  ExRow? _exDef;
  final Map<int, ExRow> _exGov = {};
  Future<CourierPayData>? _loaded;

  @override
  void dispose() {
    _exDef?.dispose();
    for (final r in _exGov.values) {
      r.dispose();
    }
    _def?.dispose();
    for (final r in _ctrls.values) {
      r.dispose();
    }
    super.dispose();
  }

  /// لو التحميل اتكرر (تحديث/retry) بنعمل controllers جديدة بالقيم الجديدة.
  void _sync(CourierPayData d, Future<CourierPayData> f) {
    if (!identical(_loaded, f)) {
      _loaded = f;
      _def?.dispose();
      _def = null;
      for (final r in _ctrls.values) {
        r.dispose();
      }
      _ctrls.clear();
    }
    _def ??= (PayRow(saved: true)..fill(d.def));
    // الاستثناءات: الافتراضي + الموجود على السيرفر. بنعيد التعبئة من الداتا
    // الجديدة بعد أي حفظ، فاللي على الشاشة هو اللي على السيرفر.
    _exDef = (_exDef ?? ExRow())..fill(d.exDef);
    for (final g in d.exRows.keys.toList()) {
      _exGov[g] = (_exGov[g] ?? ExRow(govId: g))..fill(d.exRows[g] ?? const {});
    }
    for (final g in _exGov.keys.toList()) {
      if (!d.exRows.containsKey(g)) {
        _exGov.remove(g)?.dispose();
      }
    }
    final keys = {for (final r in d.rows) r.key};
    _ctrls.removeWhere((k, v) {
      if (keys.contains(k)) return false;
      v.dispose();
      return true;
    });
    for (final r in d.rows) {
      _ctrls[r.key] ??= (PayRow(govId: r.govId, saved: r.saved)..fill(r.pay));
    }
  }

  PayRow _row(int key) => _ctrls[key]!;

  Map<String, String> _pay(PayRow r) => {
    'per_km_pickup': r.pk.text.trim(),
    'pickup_fee': r.pf.text.trim(),
    'per_km_delivery': r.dk.text.trim(),
    'delivery_fee': r.df.text.trim(),
    'order_fee': r.of.text.trim(),
  };

  Future<void> _save(int key, int? govId, PayRow r) async {
    final res = await context.read<CourierPayCubit>().save(
      key: key,
      govId: govId,
      pay: _pay(r),
    );
    if (mounted && res != null) toast(context, res.$1, error: res.$2);
  }

  Future<void> _remove(CourierPayRowData d) async {
    if (d.saved && d.govId != null) {
      if (!await confirmDialog(
        context,
        kGovernoratePayDeleteConfirm,
        ok: kClear,
      )) {
        return;
      }
    }
    if (!mounted) return;
    final res = await context.read<CourierPayCubit>().remove(d.key);
    if (mounted && res != null) toast(context, res.$1, error: res.$2);
  }

  Widget _fields(PayRow r) => Wrap(
    spacing: 10,
    runSpacing: 6,
    children: [
      SizedBox(
        width: AppSizes.colMd,
        child: numField(r.pk, kCourierToStoreKm, tip: kCourierToStoreKmTip),
      ),
      SizedBox(
        width: AppSizes.col,
        child: numField(r.pf, kPickupFee, tip: kPickupFeeTip),
      ),
      SizedBox(
        width: AppSizes.colMd,
        child: numField(r.dk, kStoreToCustomerKm, tip: kStoreToCustomerKmTip),
      ),
      // «رسم التوصيل»: قراءة بس. الرقم ده شرائح courier_pay اللي الأجر بيتحسب
      // منها فعلًا، والخانة القديمة كانت بتكتب governorates.delivery_fee اللي
      // مفيش دالة واحدة في الداتابيز بتقراه — يعني تعديل من غير أي أثر.
      SizedBox(
        width: AppSizes.colMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(kCourierPayRealDeliveryFee,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
                ),
                infoTip(kCourierPayRealDeliveryFeeTip),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              r.df.text.trim().isEmpty ? '-' : '${r.df.text.trim()} ج.م',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      SizedBox(
        width: AppSizes.col,
        child: numField(r.of, kOrderFee, tip: kOrderFeeTip),
      ),
    ],
  );


  /// استثناءات الحالات غير الناجحة — أربع خانات مستقلة تمامًا عن أرقام
  /// `courier_pay`، ومالهاش أي مقارنة معاها (قرار ٦ ديسمبر). بتتحفظ في
  /// `courier_pay_exception:<gov>` عن طريق نفس الـPUT بتاع الشاشة.
  Widget _exceptionCard(CourierPayData d, bool busy) {
    final govName = {
      for (final g in d.govs) if (g['id'] is int) g['id'] as int: '${g['name_ar'] ?? g['id']}',
    };
    final free = d.govs.where((g) => g['id'] is int && !_exGov.containsKey(g['id'])).toList();

    Widget saveButton(ExRow r) => FilledButton.icon(
      onPressed: busy
          ? null
          : () async {
              final res = await context
                  .read<CourierPayCubit>()
                  .saveException(govId: r.govId, ex: r.values);
              if (mounted && res != null) toast(context, res.$1, error: res.$2);
            },
      icon: const Icon(Icons.save_outlined, size: 18),
      label: const Text(kSave),
    );

    Widget rowBlock(String title, ExRow r) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              SizedBox(width: AppSizes.colMd, child: numField(r.pk, kCourierPayExceptionPickupKm)),
              SizedBox(width: AppSizes.colMd, child: numField(r.pf, kCourierPayExceptionPickupFee)),
              SizedBox(width: AppSizes.colMd, child: numField(r.ok, kCourierPayExceptionOutboundKm)),
              SizedBox(width: AppSizes.colMd, child: numField(r.rk, kCourierPayExceptionReturnKm)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(alignment: AlignmentDirectional.centerStart, child: saveButton(r)),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  kCourierPayExceptionTitle,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: AppText.sizeLg),
                ),
                infoTip(kCourierPayExceptionTip),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            rowBlock(kCourierPayExceptionDefault, _exDef!),
            for (final e in _exGov.entries)
              rowBlock(govName[e.key] ?? '${e.key}', e.value),
            if (free.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: kCourierPayExceptionAddGov),
                      items: [
                        for (final g in free)
                          DropdownMenuItem<int>(value: g['id'] as int, child: Text('${g['name_ar']}')),
                      ],
                      onChanged: busy
                          ? null
                          : (v) {
                              if (v == null) return;
                              setState(() => _exGov[v] = ExRow(govId: v));
                            },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    String title,
    Widget head,
    PayRow r,
    bool busy, {
    String? help,
    VoidCallback? onRemove,
    required VoidCallback onSave,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: AppText.sizeLg,
                      ),
                    ),
                    if (help != null) infoTip(help),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: kDanger,
                  ),
                ),
            ],
          ),
          head,
          const SizedBox(height: AppSpacing.sm),
          _fields(r),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: busy ? null : onSave,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text(kSave),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _govCard(CourierPayRowData r, CourierPayData d, bool busy) {
    final taken = d.rows
        .where((x) => x.key != r.key && x.govId != null)
        .map((x) => x.govId)
        .toSet();
    final items = d.govs
        .where((g) => g['id'] == r.govId || !taken.contains(g['id']))
        .toList();
    return _card(
      kCourierGovernoratePay,
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: DropdownButtonFormField<int>(
          initialValue: r.govId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: kGovernorate),
          items: [
            for (final g in items)
              DropdownMenuItem<int>(
                value: g['id'] as int,
                child: Text('${g['name_ar']}'),
              ),
          ],
          onChanged: r.saved
              ? null
              : (v) => context.read<CourierPayCubit>().setGov(r.key, v),
        ),
      ),
      _row(r.key),
      busy,
      onRemove: () => _remove(r),
      onSave: () => _save(r.key, r.govId, _row(r.key)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<CourierPayCubit>();
    return BlocBuilder<CourierPayCubit, CourierPayState>(
      builder: (context, s) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            kNavCourierPay,
            actions: [
              IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh)),
            ],
          ),
          Expanded(
            child: Loader<CourierPayData>(
              future: s.future,
              onRetry: c.reload,
              builder: (d) {
                _sync(d, s.future);
                return ListView(
                  padding: pagePad(context, top: 8),
                  children: [
                    _card(
                      kDefaultPay,
                      const SizedBox.shrink(),
                      _def!,
                      s.busy,
                      help: kCourierPayIntroTip,
                      onSave: () => _save(0, null, _def!),
                    ),
                    for (final r in d.rows) _govCard(r, d, s.busy),
                    _exceptionCard(d, s.busy),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: c.addRow,
                          icon: const Icon(Icons.add),
                          label: const Text(kCourierCustomGovernoratePay),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// صف استثناء: أربع خانات، مستقلة عن [PayRow] بالكامل.
class ExRow {
  ExRow({this.govId});
  final int? govId; // null = الافتراضي
  final pk = TextEditingController();
  final pf = TextEditingController();
  final ok = TextEditingController();
  final rk = TextEditingController();

  void fill(Map<String, String> v) {
    pk.text = v['per_km_pickup'] ?? '';
    pf.text = v['pickup_fee'] ?? '';
    ok.text = v['per_km_outbound'] ?? '';
    rk.text = v['per_km_return'] ?? '';
  }

  Map<String, String> get values => {
    'per_km_pickup': pk.text.trim(),
    'pickup_fee': pf.text.trim(),
    'per_km_outbound': ok.text.trim(),
    'per_km_return': rk.text.trim(),
  };

  void dispose() {
    pk.dispose();
    pf.dispose();
    ok.dispose();
    rk.dispose();
  }
}
