import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/utils/compress.dart';
import '../../../core/widgets/forms.dart';

part 'store_types_edit.dart';

/// التصنيفات الرئيسية (أنواع المتاجر): مطاعم، ماركت، صيدلية، إلكترونيات، ملابس...
/// المستوى الأول في التقسيم: كل متجر بيتحط تحت تصنيف رئيسي واحد من فورم المتجر،
/// وكل تصنيف فرعي (برجر، بيتزا...) بيتبع تصنيف رئيسي واحد من شاشة التصنيفات الفرعية.
/// الشريط في الرئيسية عند العميل بيظهر لما يبقى فيه أكتر من تصنيف مفعّل،
/// وطول ما المفعّل هو "مطاعم" بس مفيش أي تغيير ظاهر للعميل.
class StoreTypesPage extends StatefulWidget {
  const StoreTypesPage({super.key});
  @override
  State<StoreTypesPage> createState() => _StoreTypesPageState();
}

class _StoreTypesPageState extends State<StoreTypesPage> {
  Future<List<Map<String, dynamic>>>? _f;
  Map<String, int> _restCounts = {};
  Map<String, int> _catCounts = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = Api.i.list('store-types');
    });
    Api.i.list('restaurants').then((rows) {
      final m = <String, int>{};
      for (final r in rows) {
        final k = '${r['store_type_id'] ?? ''}';
        if (k.isEmpty) continue;
        m[k] = (m[k] ?? 0) + 1;
      }
      if (mounted) setState(() => _restCounts = m);
    }).catchError((_) {});
    Api.i.list('food-categories').then((rows) {
      final m = <String, int>{};
      for (final c in rows) {
        final k = '${c['store_type_id'] ?? ''}';
        if (k.isEmpty) continue;
        m[k] = (m[k] ?? 0) + 1;
      }
      if (mounted) setState(() => _catCounts = m);
    }).catchError((_) {});
  }

  Future<bool> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      Api.i.clearCache();
      _load();
      return true;
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return false;
    }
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
          backgroundColor: Colors.grey.shade200);
    }
    return CircleAvatar(
      radius: r,
      backgroundColor: color ?? const Color(0xFFE3F4EA),
      child: Text(name.isEmpty ? '؟' : name.substring(0, 1),
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: r * .8,
              color: color == null ? const Color(0xFF0F6944) : Colors.white)),
    );
  }

  static Color? hexColor(String s) {
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(s)) return null;
    return Color(int.parse('FF${s.substring(1)}', radix: 16));
  }

  /// سطر شرح صغير تحت أي حقل في الفورم، بنفس ستايل باقي فورمز الأدمن
  static Widget _h(String t) => Padding(
        padding: const EdgeInsets.only(top: 3, bottom: 10),
        child: Text(t, style: TextStyle(fontSize: 12, height: 1.45, color: Colors.grey.shade700)),
      );

  /// أسماء الأنواع المفعّلة دلوقتي (بترتيب الشاشة) — الشرح فوق بيتكتب من البيانات مش ثابت.
  String _activeNames(List<Map<String, dynamic>> list) {
    final on = [
      for (final t in list)
        if (t['is_active'] == true) '${t['name_ar'] ?? t['name_en'] ?? ''}'
    ];
    return on.isEmpty ? 'مفيش أي نوع مفعّل' : on.join('، ');
  }

  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  Future<void> _confirmDelete(Map<String, dynamic> t) async {
    final n = _restCounts['${t['id']}'] ?? 0;
    final k = _catCounts['${t['id']}'] ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('مسح تصنيف رئيسي "${t['name_ar']}"؟'),
        content: Text(n > 0 || k > 0
            ? 'النوع ده عليه $n متجر و $k تصنيف، فمش هيترضى مسحه. انقلهم لنوع تاني الأول.'
            : 'المسح نهائي. النوع مفيهوش متاجر ولا تصنيفات، فيتعمله مسح عادي.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          if (n == 0 && k == 0)
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('امسح')),
        ],
      ),
    );
    if (ok == true) {
      await _guard(() => Api.i.remove('store-types', t['id'] as String), done: 'اتمسح');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader('التصنيفات الرئيسية', actions: [
          IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
          FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('تصنيف رئيسي')),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: _f,
            onRetry: _load,
            builder: (list) {
              if (list.isEmpty) return emptyPage('مفيش تصنيفات رئيسية لسه');
              return ListView(padding: pagePad(context), children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                      'التصنيف الرئيسي هو نوع المتجر (مطاعم، ماركت، صيدلية، إلكترونيات، ملابس...). كل متجر بيتحط تحت تصنيف رئيسي واحد من فورم المتجر، وكل تصنيف فرعي (برجر، بيتزا...) بيتبع تصنيف رئيسي واحد، فالمتجر مايختارش غير تصنيفات تصنيفه الرئيسي. في الرئيسية عند العميل الشريط بيظهر لما يبقى فيه أكتر من تصنيف رئيسي مفعّل، وبيعرض متاجر وتصنيفات التصنيف المختار بس. '
                      'المفعّل دلوقتي: ${_activeNames(list)}.',
                      style: const TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                ),
                for (final t in list)
                  Card(
                    child: ResTile(
                      leading: _avatar(t),
                      title: Text('${t['name_ar'] ?? t['name_en'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        [
                          if ('${t['name_en'] ?? ''}'.isNotEmpty) '${t['name_en']}',
                          'ترتيب ${t['sort_order'] ?? 0}',
                          '${_restCounts['${t['id']}'] ?? 0} متجر',
                          '${_catCounts['${t['id']}'] ?? 0} تصنيف',
                          if (t['is_active'] != true) 'مقفول',
                        ].join('  •  '),
                      ),
                      actions: [
                        Switch(
                          value: t['is_active'] == true,
                          onChanged: (v) =>
                              _guard(() => Api.i.update('store-types', t['id'] as String, {'is_active': v}),
                                  done: v ? 'اتفعّل' : 'اتقفل'),
                        ),
                        IconButton(
                            onPressed: () => _edit(t),
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'تعديل'),
                        IconButton(
                            onPressed: () => _confirmDelete(t),
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'مسح'),
                      ],
                    ),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
