import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../../core/utils/compress.dart';
import '../../ads/presentation/ads_text.dart';
import '../state/food_categories_cubit.dart';

part 'food_categories_edit.dart';

/// التصنيفات الفرعية: الدايرة اللي بتظهر في الرئيسية عند العميل تحت شريط التصنيفات
/// الرئيسية (زي طلبات). كل تصنيف فرعي بيتبع تصنيف رئيسي واحد (نوع متجر).
/// كل تصنيف ليه اسم داخلي (label) إلزامي، واسم عرض عربي/إنجليزي وصورة اختياريين -
/// بس لازم صورة أو اسم عرض واحد على الأقل. الربط بالمتاجر بالـ id، فتغيير الاسم آمن في أي وقت.
///
/// الحالة كلها فى FoodCategoriesCubit؛ الشاشة بترسم وبتفتح حوار الإضافة/التعديل.
class FoodCategoriesPage extends StatelessWidget {
  const FoodCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => FoodCategoriesCubit(),
        child: const _FoodCategoriesBody(),
      );
}

class _FoodCategoriesBody extends StatefulWidget {
  const _FoodCategoriesBody();
  @override
  State<_FoodCategoriesBody> createState() => _FoodCategoriesPageState();
}

class _FoodCategoriesPageState extends State<_FoodCategoriesBody> {
  FoodCategoriesCubit get _cubit => context.read<FoodCategoriesCubit>();

  /// اختصارات للجزء اللى فيه حوار الإضافة/التعديل.
  List<Map<String, dynamic>> get _list => _cubit.state.list;
  List<Map<String, dynamic>> get _types => _cubit.state.types;
  Map<String, int> get _counts => _cubit.state.counts;

  String _typeName(Map<String, dynamic> c) => _cubit.typeName(c);

  /// سطر سعر اليوم للتصنيف — الرقم من `GET admin/ads/prices` مش مكتوب فى الكود.
  /// سطر سعر الإعلان تحت التصنيف: سعره الخاص، أو إن مفيش سعر خاص.
  /// سعر «كل التصنيفات» سعر عام واحد، فبيتعرض مرة واحدة فوق القايمة مش في كل صف.
  Widget _adsPriceLine(Map<String, dynamic> c) {
    const style = TextStyle(fontSize: AppText.sizeXs, color: kInkSoft);
    final p = _cubit.categoryAdsPrice('${c['id']}');
    return Text(p == null ? kAdsNoCustomPrice : categoryAdsPriceLine(p), style: style);
  }

  /// سعر حملة «كل التصنيفات» من إعدادات المنصة (سعر عام واحد لكل التصنيفات).
  num? _allAdsPrice() => _cubit.allAdsPrice();

  void _load() => _cubit.load();

  Future<bool> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      _cubit.load(clearCache: true);
      return true;
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return false;
    }
  }

  Widget _avatar(Map<String, dynamic> c, {double r = 22}) {
    final url = '${c['image_url'] ?? ''}';
    final name = '${c['name_ar'] ?? c['name_en'] ?? c['label'] ?? ''}';
    final color = hexColor('${c['color'] ?? ''}');
    if (url.startsWith('http')) {
      return CircleAvatar(
          radius: r,
          backgroundImage: NetworkImage(url),
          onBackgroundImageError: (_, _) {},
          backgroundColor: kFill);
    }
    return CircleAvatar(
      radius: r,
      backgroundColor: color ?? kBrandSoft,
      child: Text(name.isEmpty ? kQuestionMark : name.substring(0, 1),
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: r * .8,
              color: color == null ? kBrand : kWhite)),
    );
  }

  static Color? hexColor(String s) {
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(s)) return null;
    return Color(int.parse('FF${s.substring(1)}', radix: 16));
  }

  String _when(Map<String, dynamic> d) {
    final s = d['starts_at'], e = d['ends_at'];
    if (s == null && e == null) return kAlways;
    return '${s == null ? kFromNow : 'من ${dOnly(s)}'}  ${e == null ? kNoEndDate : 'إلى ${dOnly(e)}'}';
  }

  /// سطر شرح صغير تحت أي حقل في الفورم، بنفس ستايل باقي فورمز الأدمن
  static Widget _h(String t) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.md),
        child: Text(t, style: TextStyle(fontSize: AppText.sizeXs, height: 1.45, color: kInkSoft)),
      );

  Future<void> _reload() async {
    try {
      await _cubit.load(clearCache: true);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FoodCategoriesCubit, FoodCategoriesState>(
      builder: (context, st) {
        final shown = _cubit.shown();
        return PullToRefresh(
          onRefresh: _reload,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PageHeader(kNavFoodCategories, actions: [
              SearchBox(hint: kCategorySearchHint, onChanged: _cubit.setQuery),
              IconButton(
                  onPressed: () => _cubit.load(clearCache: true),
                  icon: const Icon(Icons.refresh),
                  tooltip: kRefresh),
              FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text(kCategoryNew)),
            ]),
            Expanded(
              child: Loader<List<Map<String, dynamic>>>(
                future: st.future,
                onRetry: _load,
                builder: (list) {
                  if (list.isEmpty) return emptyPage(kCategoriesEmpty);
                  return ListView(padding: pagePad(context), children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Text(
                          kCategoriesIntroTip,
                          style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
                    ),
                    if (_allAdsPrice() != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(allCategoriesAdsPriceLine(_allAdsPrice()!),
                            style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
                      ),
                    if (st.types.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Wrap(spacing: 8, runSpacing: 8, children: [
                          FilterChip(
                              label: const Text(kAllTypes),
                              selected: st.typeFilter == null,
                              onSelected: (_) => _cubit.setType(null)),
                          for (final t in st.types)
                            FilterChip(
                                label: Text('${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : kClosedSuffix}'),
                                selected: st.typeFilter == '${t['id']}',
                                onSelected: (_) => _cubit.setType('${t['id']}')),
                        ]),
                      ),
                    for (final c in shown)
                      Card(
                        child: ResTile(
                          leading: _avatar(c),
                          title: Text('${c['label']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                [
                                  if (_typeName(c).isNotEmpty) 'النوع: ${_typeName(c)}',
                                  if ('${c['name_ar'] ?? ''}' != '${c['label']}' && '${c['name_ar'] ?? ''}'.isNotEmpty)
                                    'عرض: ${c['name_ar']}',
                                  if ('${c['name_en'] ?? ''}'.isNotEmpty) '${c['name_en']}',
                                  'ترتيب ${c['sort_order'] ?? 0}',
                                  '${st.counts['${c['id']}'] ?? 0} متجر',
                                  _when(c),
                                ].join('  •  '),
                              ),
                              if (st.prices.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xs),
                                _adsPriceLine(c),
                              ],
                            ],
                          ),
                          actions: [
                            Switch(
                              value: c['is_active'] == true,
                              onChanged: (v) => _guard(
                                  () => _cubit.setActive(c['id'] as String, v)),
                            ),
                            IconButton(onPressed: () => _edit(c), icon: const Icon(Icons.edit_outlined)),
                            IconButton(onPressed: () => _del(c), icon: const Icon(Icons.delete_outline)),
                          ],
                        ),
                      ),
                  ]);
                },
              ),
            ),
          ]),
        );
      },
    );
  }
}
