import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../ads/data/ads_api.dart';
import '../../ads/presentation/ads_text.dart';

import '../../../core/core.dart';
import '../domain/restaurants_data.dart';
import '../state/restaurants_cubit.dart';
import 'restaurant_form.dart';
import 'subscription_form.dart';
import 'hours_form.dart';
import 'store_codes_actions.dart';
import 'store_codes_issue.dart';

part 'restaurants_actions.dart';
part 'restaurants_card.dart';
part 'restaurants_details.dart';

/// شاشة المتاجر: بترسم RestaurantsState من الـRestaurantsCubit.
/// البيانات والفلاتر وكل نداءات السيرفر فى الكيوبت، والشاشة بتفتح الحوارات بس.
class RestaurantsPage extends StatelessWidget {
  const RestaurantsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RestaurantsCubit(),
    child: const _RestaurantsBody(),
  );
}

class _RestaurantsBody extends StatefulWidget {
  const _RestaurantsBody();
  @override
  State<_RestaurantsBody> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends State<_RestaurantsBody> {
  RestaurantsCubit get _cubit => context.read<RestaurantsCubit>();

  /// البيانات المحمّلة آخر مرة — الحوارات بتاخدها عشان تعرض التصنيفات والخطط.
  RestaurantsData? get _cache => _cubit.state.data;

  void _load() => _cubit.load();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestaurantsCubit, RestaurantsState>(
      builder: (context, st) {
        final v = _cubit.view();
        return PullToRefresh(
          onRefresh: _reload,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                kNavRestaurants,
                actions: [
                  IconButton(
                    onPressed: () => _cubit.load(clearCache: true),
                    icon: const Icon(Icons.refresh),
                    tooltip: kRefresh,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: () => _edit(null),
                    icon: const Icon(Icons.add),
                    label: const Text(kStoreNew),
                  ),
                ],
              ),
              // قسم فشل تحميله من الـbundle: بنقولها صريحة بدل ما الشاشة تبان فاضية.
              if ((st.data?.missing ?? const <String>[]).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: kDanger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      '$kBundleSectionFailed: '
                      '${st.data!.missing.map(bundleSectionLabel).join('، ')} — '
                      'اللي ظاهر فاضي مش معناه مفيش بيانات، اعمل تحديث.',
                      style: const TextStyle(color: kDanger, fontSize: AppText.sizeXs),
                    ),
                  ),
                ),
              Expanded(
                child: Loader<RestaurantsData>(
                  future: st.future,
                  onRetry: _load,
                  builder: (d0) {
                    // الاشتراكات بتوصل في emit تاني بعد أول رسم، فقيمة الـfuture
                    // القديمة مفيهاش اشتراكات. الكارت لازم يقرا أحدث حالة،
                    // وإلا كل متجر عنده اشتراك يظهر «مفيش اشتراك».
                    final d = st.data ?? d0;
                    final rows = v.rows;
                    final chip = Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SearchBox(
                          hint: kStoreSearchHint,
                          width: 300,
                          onChanged: (val) => _cubit.setQuery(val),
                        ),
                        SizedBox(
                          width: AppSizes.mapSm,
                          child: DropdownButtonFormField<String>(
                            initialValue: st.status,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: kStatus,
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text(kAll)),
                              DropdownMenuItem(
                                value: 'open',
                                child: Text(kOpenForCustomer),
                              ),
                              DropdownMenuItem(
                                value: 'closed',
                                child: Text(kClosedForCustomer),
                              ),
                              DropdownMenuItem(
                                value: 'expired',
                                child: Text(kNoOrExpiredSubscription),
                              ),
                            ],
                            onChanged: (val) => _cubit.setStatus(val ?? 'all'),
                          ),
                        ),
                        if (d.storeTypes.length > 1)
                          SizedBox(
                            width: AppSizes.media,
                            child: DropdownButtonFormField<String?>(
                              initialValue: st.typeFilter,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: kStoreType,
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(kAllCategories),
                                ),
                                for (final t in d.storeTypes)
                                  DropdownMenuItem<String?>(
                                    value: '${t['id']}',
                                    child: Text(
                                      '${t['name_ar'] ?? t['name_en'] ?? ''}',
                                    ),
                                  ),
                              ],
                              onChanged: _cubit.setType,
                            ),
                          ),
                        FilterChip(
                          label: Text('المحذوفة (${v.archivedCount})'),
                          selected: st.showArchived,
                          onSelected: _cubit.setArchived,
                        ),
                      ],
                    );
                    if (rows.isEmpty) {
                      return ListView(
                        padding: pagePad(context),
                        children: [
                          chip,
                          const SizedBox(height: AppSpacing.md),
                          emptyState(
                            st.showArchived
                                ? kNoDeletedStores
                                : (st.typeFilter != null ||
                                      st.q.trim().isNotEmpty ||
                                      st.status != 'all')
                                ? kStoresNoSearchResults
                                : kStoresEmpty,
                          ),
                        ],
                      );
                    }
                    return ListView.separated(
                      padding: pagePad(context),
                      itemCount: rows.length + 2,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (c, i) {
                        if (i == 0) return chip;
                        if (i == rows.length + 1) {
                          return v.total > rows.length
                              ? Center(
                                  child: OutlinedButton(
                                    onPressed: _cubit.showMore,
                                    child: Text(
                                      'عرض المزيد (${v.total - rows.length} متجر)',
                                    ),
                                  ),
                                )
                              : const SizedBox();
                        }
                        final r = rows[i - 1];
                        final s = d.subOf(r['id'] as String);
                        final end = s == null
                            ? null
                            : DateTime.tryParse('${s['ends_at']}');
                        final expired =
                            end == null || end.isBefore(DateTime.now());
                        final active = r['is_active'] == true;
                        final published = r['is_published'] == true;
                        final accepting = r['is_accepting_orders'] == true;
                        final archived = r['archived_at'] != null;
                        final Color statusColor = archived || !active
                            ? kDanger
                            : !published
                            ? kWarn
                            : !accepting
                            ? kAmber
                            : kSuccess;
                        final baseStatus = archived
                            ? kDeletedArchived
                            : !active
                            ? kStopped
                            : !published
                            ? kNotVisibleToCustomers
                            : !accepting
                            ? kClosedForOrders
                            : kOn;
                        // محافظة مش متطابقة = سعر التوصيل بيرجع أعلى قيمة (45) بصمت، فلازم تبان
                        final govBad = r['gov_unresolved'] == true;
                        final statusText = govBad
                            ? '$baseStatus • المحافظة مش متطابقة'
                            : baseStatus;
                        return _card(
                          d,
                          r,
                          s,
                          expired,
                          statusText,
                          govBad ? kDanger : statusColor,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
