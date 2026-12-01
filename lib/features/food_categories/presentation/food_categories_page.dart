import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/utils/compress.dart';
import '../../../core/widgets/forms.dart';

part 'food_categories_edit.dart';

/// التصنيفات الفرعية: الدايرة اللي بتظهر في الرئيسية عند العميل تحت شريط التصنيفات
/// الرئيسية (زي طلبات). كل تصنيف فرعي بيتبع تصنيف رئيسي واحد (نوع متجر).
/// كل تصنيف ليه اسم داخلي (label) إلزامي، واسم عرض عربي/إنجليزي وصورة اختياريين -
/// بس لازم صورة أو اسم عرض واحد على الأقل. الربط بالمتاجر بالـ id، فتغيير الاسم آمن في أي وقت.
class FoodCategoriesPage extends StatefulWidget {
  const FoodCategoriesPage({super.key});
  @override
  State<FoodCategoriesPage> createState() => _FoodCategoriesPageState();
}

class _FoodCategoriesPageState extends State<FoodCategoriesPage> {
  Future<List<Map<String, dynamic>>>? _f;
  Map<String, int> _counts = {};
  List<Map<String, dynamic>> _list = [];
  List<Map<String, dynamic>> _govs = [];
  List<Map<String, dynamic>> _types = [];
  String? _typeFilter;
  String _q = '';
  List<Map<String, dynamic>> _rs = [];
  List<Map<String, dynamic>> _links = [];

  /// اسم نوع المتجر اللي التصنيف تابع له (زي \"مطاعم\").
  String _typeName(Map<String, dynamic> c) {
    final id = '${c['store_type_id'] ?? ''}';
    for (final t in _types) {
      if ('${t['id']}' == id) return '${t['name_ar'] ?? t['name_en'] ?? ''}';
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = Api.i.list('food-categories');
    });
    Api.i.get('restaurant-food-categories').then((j) {
      final links = ((j as Map)['links'] as List).cast<Map<String, dynamic>>();
      _links = links;
      final m = <String, int>{};
      for (final l in links) {
        final k = '${l['category_id']}';
        m[k] = (m[k] ?? 0) + 1;
      }
      if (mounted) setState(() => _counts = m);
    }).catchError((_) {});
    Api.i.list('restaurants').then((rs) {
      if (mounted) setState(() => _rs = rs);
    }).catchError((_) {});
    Api.i.get('governorates').then((j) {
      final gs = ((j as Map)['governorates'] as List).cast<Map<String, dynamic>>();
      if (mounted) setState(() => _govs = gs);
    }).catchError((_) {});
    Api.i.list('store-types').then((ts) {
      if (mounted) setState(() => _types = ts);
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

  Widget _avatar(Map<String, dynamic> c, {double r = 22}) {
    final url = '${c['image_url'] ?? ''}';
    final name = '${c['name_ar'] ?? c['name_en'] ?? c['label'] ?? ''}';
    final color = hexColor('${c['color'] ?? ''}');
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

  String _when(Map<String, dynamic> d) {
    final s = d['starts_at'], e = d['ends_at'];
    if (s == null && e == null) return 'دايماً';
    return '${s == null ? 'من الآن' : 'من ${dOnly(s)}'}  ${e == null ? 'بدون نهاية' : 'إلى ${dOnly(e)}'}';
  }

  /// سطر شرح صغير تحت أي حقل في الفورم، بنفس ستايل باقي فورمز الأدمن
  static Widget _h(String t) => Padding(
        padding: const EdgeInsets.only(top: 3, bottom: 10),
        child: Text(t, style: TextStyle(fontSize: 12, height: 1.45, color: Colors.grey.shade700)),
      );

  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader('التصنيفات الفرعية', actions: [
          SearchBox(hint: 'ابحث بالاسم أو برقم متجر', onChanged: (v) => setState(() => _q = v)),
          IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
          FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('تصنيف فرعي جديد')),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: _f,
            onRetry: _load,
            builder: (list) {
              _list = list;
              if (list.isEmpty) return emptyPage('مفيش تصنيفات لسه');
              final qq = _q.trim().toLowerCase();
              final storeIds = {for (final r in _rs) if (qq.isNotEmpty && storeMatches(r, _q)) '${r['id']}'};
              final linked = {for (final l in _links) if (storeIds.contains('${l['restaurant_id']}')) '${l['category_id']}'};
              final shown = list
                  .where((c) => _typeFilter == null || '${c['store_type_id'] ?? ''}' == _typeFilter)
                  .where((c) =>
                      qq.isEmpty ||
                      linked.contains('${c['id']}') ||
                      '${c['label']} ${c['name_ar'] ?? ''} ${c['name_en'] ?? ''}'.toLowerCase().contains(qq))
                  .toList();
              return ListView(padding: pagePad(context), children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                      'دي التصنيفات الفرعية: الدواير اللي بتظهر في الرئيسية عند العميل تحت شريط التصنيفات الرئيسية، وبتفلتر المتاجر (زي طلبات). مش هي أقسام المنتجات (مشروبات، سندوتشات...) جوه كل متجر - دي من شاشة "المنتجات". ربط المتاجر بالتصنيفات بيتعمل من فورم المتجر. كل تصنيف فرعي بيتبع تصنيف رئيسي واحد (مطاعم، ماركت، صيدلية...) من شاشة "التصنيفات الرئيسية"، والعميل بيشوف تصنيفات التصنيف اللي هو واقف عليه بس.',
                      style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                ),
                if (_types.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Wrap(spacing: 8, runSpacing: 8, children: [
                      FilterChip(
                          label: const Text('كل الأنواع'),
                          selected: _typeFilter == null,
                          onSelected: (_) => setState(() => _typeFilter = null)),
                      for (final t in _types)
                        FilterChip(
                            label: Text('${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : ' (مقفول)'}'),
                            selected: _typeFilter == '${t['id']}',
                            onSelected: (_) => setState(() => _typeFilter = '${t['id']}')),
                    ]),
                  ),
                for (final c in shown)
                  Card(
                    child: ResTile(
                      leading: _avatar(c),
                      title: Text('${c['label']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        [
                          if (_typeName(c).isNotEmpty) 'النوع: ${_typeName(c)}',
                          if ('${c['name_ar'] ?? ''}' != '${c['label']}' && '${c['name_ar'] ?? ''}'.isNotEmpty)
                            'عرض: ${c['name_ar']}',
                          if ('${c['name_en'] ?? ''}'.isNotEmpty) '${c['name_en']}',
                          'ترتيب ${c['sort_order'] ?? 0}',
                          '${_counts['${c['id']}'] ?? 0} متجر',
                          _when(c),
                        ].join('  •  '),
                      ),
                      actions: [
                        Switch(
                          value: c['is_active'] == true,
                          onChanged: (v) =>
                              _guard(() => Api.i.update('food-categories', c['id'] as String, {'is_active': v})),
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
  }
}
