import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/coupons_repo.dart';
import '../state/coupon_form_cubit.dart';
import '../state/coupons_cubit.dart';

/// الويدجت بيرسم CouponsState بس، والنداءات كلها فى CouponsCubit.
class CouponsPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final CouponsRepo? repo;

  /// الساعة اللي بنحسب بيها انتهاء الكوبونات؛ الاختبارات بتثبّتها.
  final DateTime Function()? clock;
  const CouponsPage({super.key, this.repo, this.clock});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CouponsCubit(repo: repo),
    child: _CouponsView(clock: clock),
  );
}

class _CouponsView extends StatelessWidget {
  final DateTime Function()? clock;
  const _CouponsView({this.clock});

  /// الحالة الفعلية للكوبون: العلم المخزّن + تاريخ الانتهاء.
  OfferPhase _phase(Map<String, dynamic> c, DateTime? now) => offerPhaseOf(
        storedActive: c['is_active'] == true,
        endsAt: c['expires_at'] == null ? null : '${c['expires_at']}',
        now: now,
      );

  Future<void> _edit(
    BuildContext context, [
    Map<String, dynamic>? c,
    Map<String, dynamic>? draft,
  ]) async {
    final page = context.read<CouponsCubit>();
    final src = draft ?? c;
    final form = CouponFormCubit(src: src, defaultRid: page.state.rid);
    final code = TextEditingController(text: '${src?['code'] ?? ''}');
    final value = TextEditingController(
      text: src == null ? '' : '${numOf(src['discount_value'])}',
    );
    final minO = TextEditingController(
      text: src == null ? '0' : '${numOf(src['min_order_amount'])}',
    );
    final limit = TextEditingController(
      text: src?['usage_limit'] == null ? '' : '${src!['usage_limit']}',
    );

    CouponFormInputs inputs() => CouponFormInputs(
      code: code.text,
      value: value.text,
      minOrder: minO.text,
      limit: limit.text,
    );

    final ok = await showDialogChecked(
      () => form.validate(inputs()),
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => form,
        child: _CouponEditor(
          coupon: c,
          restaurants: page.state.restaurants,
          code: code,
          value: value,
          minOrder: minO,
          limit: limit,
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final body = form.body(inputs());
    final res = await page.save(
      couponId: c?['id'] as String?,
      rid: form.state.rid,
      body: body,
    );
    if (!context.mounted) return;
    if (res.$2) {
      toast(context, res.$1, error: true);
      await _edit(context, c, {'restaurant_id': form.state.rid, ...body});
      return;
    }
    toast(context, res.$1);
  }

  Future<void> _del(BuildContext context, Map<String, dynamic> c) async {
    if (!await confirmDialog(context, 'مسح الكوبون ${c['code']}؟', ok: kClear)) {
      return;
    }
    if (!context.mounted) return;
    final res = await context.read<CouponsCubit>().remove(c);
    if (context.mounted) toast(context, res.$1, error: res.$2);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CouponsCubit>();
    return PullToRefresh(
      onRefresh: cubit.reload,
      child: BlocBuilder<CouponsCubit, CouponsState>(
        builder: (context, s) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              kNavCoupons,
              actions: [
                SearchBox(hint: kCouponsSearchHint, onChanged: cubit.setQuery),
                RestaurantPicker(
                  restaurants: s.restaurants,
                  value: s.rid,
                  onChanged: cubit.setRestaurant,
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  onPressed: cubit.refresh,
                  icon: const Icon(Icons.refresh),
                  tooltip: kRefresh,
                ),
                FilledButton.icon(
                  onPressed: s.restaurants.isEmpty
                      ? null
                      : () => _edit(context),
                  icon: const Icon(Icons.add),
                  label: const Text(kAuditEntityCoupon),
                ),
              ],
            ),
            Expanded(
              child: Loader<List<Map<String, dynamic>>>(
                future: s.future,
                onRetry: cubit.load,
                builder: (all) {
                  final now = clock?.call();
                  final list = CouponsCubit.filter(all, s.restaurants, s.query);
                  if (list.isEmpty) return emptyPage(kCouponsEmpty);
                  return ListView(
                    padding: pagePad(context),
                    children: [
                      for (final c in list)
                        Card(
                          child: ResTile(
                            title: Text(
                              '${c['code']}   ${c['discount_type'] == 'percentage' ? '${numOf(c['discount_value'])}%' : money(c['discount_value'])}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${storeNo(s.restaurants.where((x) => x['id'] == c['restaurant_id']).firstOrNull)} ${CouponsCubit.restaurantName(s.restaurants, c['restaurant_id'])}  •  أقل طلب ${money(c['min_order_amount'])}  •  استخدام ${c['usage_count'] ?? 0}/${c['usage_limit'] ?? '∞'}  •  ${c['expires_at'] == null ? kNoExpiry : 'ينتهي ${dOnly(c['expires_at'])}'}',
                            ),
                            actions: [
                              OfferStatusChip(phase: _phase(c, now)),
                              OfferActiveSwitch(
                                phase: _phase(c, now),
                                onChanged: (v) async {
                                  final res = await cubit.setActive(c, v);
                                  if (context.mounted) {
                                    toast(context, res.$1, error: res.$2);
                                  }
                                },
                              ),
                              IconButton(
                                onPressed: () => _edit(context, c),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                onPressed: () => _del(context, c),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// الحوار بيرسم CouponFormState بس، والتحقق وبناء الجسم فى CouponFormCubit.
class _CouponEditor extends StatelessWidget {
  final Map<String, dynamic>? coupon;
  final List<Map<String, dynamic>> restaurants;
  final TextEditingController code;
  final TextEditingController value;
  final TextEditingController minOrder;
  final TextEditingController limit;
  const _CouponEditor({
    required this.coupon,
    required this.restaurants,
    required this.code,
    required this.value,
    required this.minOrder,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CouponFormCubit>();
    final rs = restaurants;
    return BlocBuilder<CouponFormCubit, CouponFormState>(
      builder: (context, s) => AlertDialog(
        title: Text(coupon == null ? kCouponsNew : kCouponsEdit),
        content: SizedBox(
          width: AppSizes.square,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (coupon == null)
                  DropdownButtonFormField<String>(
                    initialValue: s.rid,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: kStore),
                    items: [
                      for (final r in rs)
                        DropdownMenuItem(
                          value: r['id'] as String,
                          child: Text(storeLabel(r)),
                        ),
                    ],
                    onChanged: cubit.setRid,
                  ),
                TextField(
                  controller: code,
                  decoration: const InputDecoration(
                    labelText: kCouponsCodeHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'percentage',
                      label: Text(kPercentLabel),
                    ),
                    ButtonSegment(
                      value: 'fixed_amount',
                      label: Text(kFixedAmount),
                    ),
                  ],
                  selected: {s.type},
                  onSelectionChanged: (v) => cubit.setType(v.first),
                ),
                numField(
                  value,
                  s.type == 'percentage' ? kCouponsPercent : kCouponsValue,
                ),
                numField(minOrder, kCouponsMinOrder),
                TextField(
                  controller: limit,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: kCouponsMaxUses),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.exp == null
                            ? kNoExpiry
                            : 'ينتهي: ${dOnly(s.exp!.toIso8601String())}',
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate:
                              s.exp ??
                              DateTime.now().add(const Duration(days: 30)),
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 1),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 3650),
                          ),
                        );
                        if (d != null) {
                          cubit.setExp(
                            DateTime(d.year, d.month, d.day, 23, 59),
                          );
                        }
                      },
                      child: const Text(kPickDate),
                    ),
                    if (s.exp != null)
                      IconButton(
                        onPressed: () => cubit.setExp(null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(kEnabled),
                  value: s.active,
                  onChanged: cubit.setActive,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(kAuditActionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(kSave),
          ),
        ],
      ),
    );
  }
}
