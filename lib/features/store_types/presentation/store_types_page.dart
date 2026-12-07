import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';
import '../domain/store_types_repo.dart';
import '../state/store_type_form_cubit.dart';
import '../state/store_types_cubit.dart';

part 'store_types_edit.dart';

/// التصنيفات الرئيسية (أنواع المتاجر): مطاعم، ماركت، صيدلية، إلكترونيات، ملابس...
/// المستوى الأول في التقسيم: كل متجر بيتحط تحت تصنيف رئيسي واحد من فورم المتجر،
/// وكل تصنيف فرعي (برجر، بيتزا...) بيتبع تصنيف رئيسي واحد من شاشة التصنيفات الفرعية.
/// الشريط في الرئيسية عند العميل بيظهر لما يبقى فيه أكتر من تصنيف مفعّل،
/// وطول ما المفعّل هو "مطاعم" بس مفيش أي تغيير ظاهر للعميل.
/// الويدجت بيرسم StoreTypesState بس، والنداءات كلها فى StoreTypesCubit.
class StoreTypesPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final StoreTypesRepo? repo;
  const StoreTypesPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => StoreTypesCubit(repo: repo),
    child: const _StoreTypesView(),
  );
}

Widget _avatar(Map<String, dynamic> t, {double r = 22}) {
  final url = '${t['image_url'] ?? ''}';
  final name = '${t['name_ar'] ?? t['name_en'] ?? ''}';
  final color = hexColor('${t['color'] ?? ''}');
  if (url.startsWith('http')) {
    return CircleAvatar(
      radius: r,
      backgroundImage: NetworkImage(url),
      onBackgroundImageError: (_, __) {},
      backgroundColor: Colors.grey.shade200,
    );
  }
  return CircleAvatar(
    radius: r,
    backgroundColor: color ?? kBrandSoft,
    child: Text(
      name.isEmpty ? kQuestionMark : name.substring(0, 1),
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: r * .8,
        color: color == null ? kBrand : Colors.white,
      ),
    ),
  );
}

Color? hexColor(String s) {
  if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(s)) return null;
  return Color(int.parse('FF${s.substring(1)}', radix: 16));
}

/// سطر شرح صغير تحت أي حقل في الفورم، بنفس ستايل باقي فورمز الأدمن
Widget _h(String t) => Padding(
  padding: const EdgeInsets.only(top: 3, bottom: 10),
  child: Text(
    t,
    style: TextStyle(fontSize: 12, height: 1.45, color: Colors.grey.shade700),
  ),
);

class _StoreTypesView extends StatelessWidget {
  const _StoreTypesView();

  Future<void> _reload(BuildContext context) async {
    final cubit = context.read<StoreTypesCubit>();
    cubit.reload();
    final f = cubit.state.future;
    if (f == null) return;
    try {
      await f;
    } catch (_) {}
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Map<String, dynamic> t,
  ) async {
    final s = context.read<StoreTypesCubit>().state;
    final n = s.restCounts['${t['id']}'] ?? 0;
    final k = s.catCounts['${t['id']}'] ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('مسح تصنيف رئيسي "${t['name_ar']}"؟'),
        content: Text(
          n > 0 || k > 0
              ? 'النوع ده عليه $n متجر و $k تصنيف، فمش هيترضى مسحه. انقلهم لنوع تاني الأول.'
              : kStoreTypeDeleteConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(kAuditActionCancel),
          ),
          if (n == 0 && k == 0)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(kDeleteIt),
            ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final res = await context.read<StoreTypesCubit>().remove(t);
    if (context.mounted) toast(context, res.$1, error: res.$2);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreTypesCubit>();
    return PullToRefresh(
      onRefresh: () => _reload(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            kNavStoreTypes,
            actions: [
              IconButton(
                onPressed: cubit.reload,
                icon: const Icon(Icons.refresh),
                tooltip: kRefresh,
              ),
              FilledButton.icon(
                onPressed: () => showStoreTypeEditor(context),
                icon: const Icon(Icons.add),
                label: const Text(kAuditEntityStoreType),
              ),
            ],
          ),
          Expanded(
            child: BlocBuilder<StoreTypesCubit, StoreTypesState>(
              builder: (context, s) => Loader<List<Map<String, dynamic>>>(
                future: s.future,
                onRetry: cubit.reload,
                builder: (list) {
                  if (list.isEmpty) return emptyPage(kStoreTypesEmpty);
                  return ListView(
                    padding: pagePad(context),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          kStoreTypesIntroTip +
                              'المفعّل دلوقتي: ${StoreTypesCubit.activeNames(list)}.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.5,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      for (final t in list)
                        Card(
                          child: ResTile(
                            leading: _avatar(t),
                            title: Text(
                              '${t['name_ar'] ?? t['name_en'] ?? ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              [
                                if ('${t['name_en'] ?? ''}'.isNotEmpty)
                                  '${t['name_en']}',
                                'ترتيب ${t['sort_order'] ?? 0}',
                                '${s.restCounts['${t['id']}'] ?? 0} متجر',
                                '${s.catCounts['${t['id']}'] ?? 0} تصنيف',
                                if (t['is_active'] != true) kDisabled,
                              ].join('  •  '),
                            ),
                            actions: [
                              Switch(
                                value: t['is_active'] == true,
                                onChanged: (v) async {
                                  final res = await cubit.setActive(t, v);
                                  if (res.$1.isEmpty || !context.mounted)
                                    return;
                                  toast(context, res.$1, error: res.$2);
                                },
                              ),
                              IconButton(
                                onPressed: () =>
                                    showStoreTypeEditor(context, type: t),
                                icon: const Icon(Icons.edit_outlined),
                                tooltip: kEdit,
                              ),
                              IconButton(
                                onPressed: () => _confirmDelete(context, t),
                                icon: const Icon(Icons.delete_outline),
                                tooltip: kClear,
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
