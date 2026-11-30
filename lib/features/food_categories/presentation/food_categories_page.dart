import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/utils/compress.dart';
import '../../../core/widgets/forms.dart';

/// تصنيفات الأكل: الدايرة اللي بتظهر في كاروسيل الرئيسية عند العميل (زي طلبات).
/// كل تصنيف ليه اسم داخلي (label) إلزامي، واسم عرض عربي/إنجليزي وصورة اختياريين -
/// بس لازم صورة أو اسم عرض واحد على الأقل. الربط بالمطاعم بالـ id، فتغيير الاسم آمن في أي وقت.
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
      final m = <String, int>{};
      for (final l in links) {
        final k = '${l['category_id']}';
        m[k] = (m[k] ?? 0) + 1;
      }
      if (mounted) setState(() => _counts = m);
    }).catchError((_) {});
    Api.i.get('governorates').then((j) {
      final gs = ((j as Map)['governorates'] as List).cast<Map<String, dynamic>>();
      if (mounted) setState(() => _govs = gs);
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

  Future<void> _edit([Map<String, dynamic>? c, Map<String, dynamic>? draft]) async {
    final src = draft ?? c;
    final isNew = c == null;
    final label = TextEditingController(text: '${src?['label'] ?? ''}');
    final nameAr = TextEditingController(text: '${src?['name_ar'] ?? ''}');
    final nameEn = TextEditingController(text: '${src?['name_en'] ?? ''}');
    final slug = TextEditingController(text: '${src?['slug'] ?? ''}');
    final alt = TextEditingController(text: '${src?['image_alt'] ?? ''}');
    final color = TextEditingController(text: '${src?['color'] ?? ''}');
    final sort = TextEditingController(text: '${src?['sort_order'] ?? 0}');
    var active = src?['is_active'] != false;
    DateTime? starts = src?['starts_at'] == null ? null : DateTime.tryParse('${src!['starts_at']}')?.toLocal();
    DateTime? ends = src?['ends_at'] == null ? null : DateTime.tryParse('${src!['ends_at']}')?.toLocal();
    String imageUrl = '${src?['image_url'] ?? ''}';
    String? parentId = src?['parent_id'] as String?;
    bool uploading = false;

    // الـ slug بيتبع الاسم لوحده طول ما المستخدم مكتبش فيه بإيده. لو كتب فيه، بنسيبه له.
    String nameSource() {
      if (nameEn.text.trim().isNotEmpty) return nameEn.text.trim();
      if (nameAr.text.trim().isNotEmpty) return nameAr.text.trim();
      return label.text.trim();
    }

    // نفس قاعدة السيرفر: أول slug فاضي، ولو محجوز نزوّد -2 و-3...
    String slugSuggestion() {
      final taken = _list.where((x) => '${x['id']}' != '${c?['id']}').map((x) => '${x['slug'] ?? ''}').toSet();
      final base = slugifyFoodCat(nameSource());
      if (!taken.contains(base)) return base;
      for (var i = 2; i < 200; i++) {
        final cand = '$base-$i';
        if (!taken.contains(cand)) return cand;
      }
      return base;
    }

    var slugAuto = slug.text.trim().isEmpty;
    var settingSlug = false;
    void syncSlug() {
      if (!slugAuto) return;
      final v = slugSuggestion();
      if (slug.text == v) return;
      settingSlug = true;
      slug.text = v;
      settingSlug = false;
    }

    label.addListener(syncSlug);
    nameAr.addListener(syncSlug);
    nameEn.addListener(syncSlug);
    slug.addListener(() {
      if (!settingSlug) slugAuto = slug.text.trim().isEmpty;
    });
    syncSlug();

    // استبعاد التصنيف نفسه وأي تصنيفات تحته من قائمة الأب عشان ميتعملش دورة (أب تحت ابنه).
    final notParent = <String>{'${c?['id']}'};
    var grew = true;
    while (grew) {
      grew = false;
      for (final x in _list) {
        final xid = '${x['id']}';
        if (!notParent.contains(xid) && notParent.contains('${x['parent_id'] ?? ''}')) {
          notParent.add(xid);
          grew = true;
        }
      }
    }

    // ظهور الرئيسية (surface = home): بدون سطر = يظهر في كل حتة افتراضياً
    var homeVisible = true;
    int? homeGov;
    final homeSort = TextEditingController();
    Map<String, dynamic>? homeRow;
    if (!isNew) {
      try {
        final rows = await Api.i.list('food-category-placements', query: {'category_id': c['id'] as String});
        homeRow = rows.cast<Map<String, dynamic>?>().firstWhere(
              (r) => r?['surface'] == 'home',
              orElse: () => null,
            );
        if (homeRow != null) {
          homeVisible = homeRow['is_visible'] != false;
          homeGov = homeRow['governorate_id'] as int?;
          homeSort.text = '${homeRow['sort_order'] ?? ''}';
        }
      } catch (_) {}
    }

    String? check() {
      if (label.text.trim().isEmpty) return 'اكتب الاسم الداخلي';
      if (nameAr.text.trim().isEmpty && nameEn.text.trim().isEmpty && imageUrl.trim().isEmpty) {
        return 'لازم صورة أو اسم عرض (عربي أو إنجليزي) واحد على الأقل';
      }
      final s = slug.text.trim().toLowerCase();
      if (s.isNotEmpty && !RegExp(r'^[a-z0-9][a-z0-9-]{1,60}$').hasMatch(s)) {
        return 'الـ slug: حروف إنجليزي صغيرة وأرقام وشرطة بس';
      }
      final cErr = BadgeStyleControls.colorError(color.text, 'اللون');
      if (cErr != null) return cErr;
      if (starts != null && ends != null && !ends!.isAfter(starts!)) return 'تاريخ النهاية لازم يكون بعد البداية';
      if (int.tryParse(sort.text.trim()) == null) return 'الترتيب رقم';
      if (homeSort.text.trim().isNotEmpty && int.tryParse(homeSort.text.trim()) == null) {
        return 'ترتيب الرئيسية رقم';
      }
      return null;
    }

    Future<void> pick(void Function(void Function()) set) async {
      final r = await FilePicker.pickFiles(type: FileType.image);
      if (r.isEmpty) return;
      final bytes = await r.first.readAsBytes();
      if (bytes.length > 20 * 1024 * 1024) {
        toast(context, 'الصورة أكبر من 20 ميجا', error: true);
        return;
      }
      set(() => uploading = true);
      try {
        // ضغط في المتصفح قبل الرفع: أقصى مقاس 512px وجودة ~85% زي ما المستخدم طلب
        final prepared = await prepareImage(bytes, maxDim: 512);
        if (prepared == null) {
          toast(context, 'الملف ده مش صورة نقراها. جرّب jpg أو png أو webp', error: true);
          return;
        }
        imageUrl = await Api.i.uploadCategoryImage(prepared.ext, prepared.bytes);
        toast(context, 'اترفعت: ${prepared.summary}');
      } catch (e) {
        toast(context, errText(e), error: true);
      } finally {
        set(() => uploading = false);
      }
    }

    final ok = await showDialogChecked(
      check,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          Widget when(String lbl, DateTime? v, void Function(DateTime?) put) => Row(children: [
                Expanded(child: Text(v == null ? '$lbl: مش محدد' : '$lbl: ${dOnly(v.toIso8601String())}')),
                TextButton(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: v ?? DateTime.now(),
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (d != null) {
                      set(() => put(DateTime(d.year, d.month, d.day, lbl == 'ينتهي' ? 23 : 0, lbl == 'ينتهي' ? 59 : 0)));
                    }
                  },
                  child: const Text('اختيار تاريخ'),
                ),
                if (v != null) IconButton(onPressed: () => set(() => put(null)), icon: const Icon(Icons.close, size: 18)),
              ]);
          final hasImg = imageUrl.startsWith('http');
          return AlertDialog(
            title: Text(isNew ? 'تصنيف أكل جديد' : 'تعديل تصنيف الأكل'),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(
                    child: Column(children: [
                      uploading
                          ? const SizedBox(width: 72, height: 72, child: Center(child: CircularProgressIndicator()))
                          : hasImg
                              ? ClipOval(
                                  child: Image.network(imageUrl, width: 72, height: 72, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 40)),
                                )
                              : _avatar(
                                  {'name_ar': nameAr.text, 'name_en': nameEn.text, 'label': label.text, 'color': color.text},
                                  r: 36),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        OutlinedButton.icon(
                          onPressed: uploading ? null : () => pick(set),
                          icon: const Icon(Icons.upload_outlined, size: 18),
                          label: Text(hasImg ? 'تغيير الصورة' : 'رفع صورة'),
                        ),
                        if (hasImg && !uploading)
                          TextButton(onPressed: () => set(() => imageUrl = ''), child: const Text('إزالة')),
                      ]),
                    ]),
                  ),
                  _h('صورة الدايرة اللي بتظهر للعميل. بتترفع من الموبايل أو الكمبيوتر وبتتضغط لوحدها قبل الرفع. لازم صورة أو اسم عرض واحد على الأقل.'),
                  TextField(
                      controller: label,
                      decoration: const InputDecoration(labelText: 'الاسم الداخلي (مطلوب)')),
                  _h('اسم داخلي للأدمن بس، مش بيظهر للعميل في أي حتة. بيفرّق التصنيفات عن بعضها في القايمة دي.'),
                  TextField(
                      controller: nameAr,
                      decoration: const InputDecoration(labelText: 'اسم العرض بالعربي (اختياري)')),
                  _h('الاسم اللي بيتحكت تحت الدايرة عند العميل. سيبه فاضي لو عايز دايرة بصورة بس.'),
                  TextField(
                      controller: nameEn,
                      decoration: const InputDecoration(labelText: 'اسم العرض بالإنجليزي (اختياري)')),
                  _h('بيظهر لما العميل بيستخدم التطبيق بالإنجليزي. لو فاضي بيستخدم العربي.'),
                  DropdownButtonFormField<String?>(
                    initialValue: parentId,
                    decoration: const InputDecoration(labelText: 'تابع لتصنيف رئيسي؟ (اختياري)'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('لا - تصنيف رئيسي مستقل')),
                      for (final p in _list.where((x) => !notParent.contains('${x['id']}')))
                        DropdownMenuItem(value: '${p['id']}', child: Text('تابع لـ ${p['label']}')),
                    ],
                    onChanged: (v) => set(() => parentId = v),
                  ),
                  _h('لو التصنيف ده فرع من تصنيف أكبر، اختار الرئيسي هنا (زي "بيتزا" تابعة لـ "إيطالي"). سيبه "لا" لو ده تصنيف مستقل - وده الأغلب. التابع بيظهر في كاروسيل الرئيسية لوحده زي أي تصنيف، والربط ده للتنظيم بس.'),
                  TextField(
                      controller: slug,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'slug (اختياري)')),
                  AnimatedBuilder(
                    animation: Listenable.merge([slug, label, nameAr, nameEn]),
                    builder: (ctx2, _) {
                      final sug = slugSuggestion();
                      if (slug.text.trim().isEmpty || slug.text.trim() == sug) return const SizedBox.shrink();
                      return Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => set(() {
                            settingSlug = true;
                            slug.text = sug;
                            settingSlug = false;
                            slugAuto = true;
                          }),
                          icon: const Icon(Icons.sync, size: 16),
                          label: Text('تحديثه من الاسم: $sug'),
                        ),
                      );
                    },
                  ),
                  _h('معرّف ثابت للروابط والتقارير، حروف إنجليزي صغيرة. بيتولد من الاسم ويتبعه لما الاسم يتغير طول ما مكتبتش فيه بإيدك - ولو كتبته بنفسك بنسيبه زي ما هو. الربط بالـ id، فتغييره مش هيفصل حاجة.'),
                  TextField(
                      controller: alt,
                      decoration: const InputDecoration(labelText: 'نص بديل للصورة (اختياري)')),
                  _h('وصف الصورة اللي بيتقال لقارئ الشاشة أو لو الصورة متحملتش.'),
                  TextField(
                      controller: color,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'لون الدايرة (اختياري)', hintText: '#0F6944')),
                  _h('لون خلفية الدايرة وحرف الاسم لما ميكونش فيه صورة. كود hex زي #0F6944.'),
                  numField(sort, 'الترتيب'),
                  _h('الأصغر يظهر الأول في الكاروسيل وفي الشبكة.'),
                  const SizedBox(height: 4),
                  when('يبدأ', starts, (v) => starts = v),
                  when('ينتهي', ends, (v) => ends = v),
                  _h('جدولة اختيارية: التصنيف يظهر من تاريخ البداية ويختفي بعد النهاية. سيبهم "مش محدد" = يظهر دايماً.'),
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('مفعّل'),
                      value: active,
                      onChanged: (v) => set(() => active = v)),
                  _h('لو مقفول، التصنيف بيختفي من الرئيسية فوراً من غير ما يتمسح ولا يفصل من المطاعم.'),
                  const Divider(height: 20),
                  const Text('ظهور الرئيسية', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('يظهر في كاروسيل الرئيسية'),
                      value: homeVisible,
                      onChanged: (v) => set(() => homeVisible = v)),
                  _h('إخفاء من الرئيسية بس من غير ما يتقفل في باقي الأماكن.'),
                  DropdownButtonFormField<int?>(
                    initialValue: homeGov,
                    decoration: const InputDecoration(labelText: 'حصر بمحافظة (اختياري)'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('كل المحافظات')),
                      for (final g in _govs)
                        DropdownMenuItem(value: g['id'] as int?, child: Text('${g['name_ar'] ?? g['name'] ?? g['id']}')),
                    ],
                    onChanged: (v) => set(() => homeGov = v),
                  ),
                  _h('لو اخترت محافظة، الدايرة بتظهر في الرئيسية لعملاء المحافظة دي بس.'),
                  numField(homeSort, 'ترتيب خاص بالرئيسية (اختياري)'),
                  _h('لو فاضي بيستخدم ترتيب التصنيف العام اللي فوق. لو التلاتة على الوضع الافتراضي (ظاهر + كل المحافظات + بدون ترتيب خاص) مش بنسجل أي إعدادات والتصنيف بيظهر عادي في كل حتة.'),
                ]),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
              FilledButton(onPressed: uploading ? null : () => Navigator.pop(ctx, true), child: const Text('حفظ')),
            ],
          );
        },
      ),
    );
    if (ok != true) return;
    if (slug.text.trim().isEmpty) slug.text = slugSuggestion();
    final body = <String, dynamic>{
      'label': label.text.trim(),
      'name_ar': nameAr.text.trim().isEmpty ? null : nameAr.text.trim(),
      'name_en': nameEn.text.trim().isEmpty ? null : nameEn.text.trim(),
      'slug': slug.text.trim().toLowerCase().isEmpty ? null : slug.text.trim().toLowerCase(),
      'image_url': imageUrl.startsWith('http') ? imageUrl : null,
      'image_alt': alt.text.trim().isEmpty ? null : alt.text.trim(),
      'color': color.text.trim().isEmpty ? null : color.text.trim().toUpperCase(),
      'parent_id': parentId,
      'sort_order': int.tryParse(sort.text.trim()) ?? 0,
      'starts_at': starts?.toUtc().toIso8601String(),
      'ends_at': ends?.toUtc().toIso8601String(),
      'is_active': active,
    };
    final okSave = await _guard(() async {
      final String catId;
      if (isNew) {
        final created = await Api.i.create('food-categories', body);
        catId = created['id'] as String;
      } else {
        await Api.i.update('food-categories', c['id'] as String, body);
        catId = c['id'] as String;
      }
      // سطر ظهور الرئيسية: مش بنسجله إلا لو فيه حاجة مختلفة عن الافتراضي
      final wantRow = !homeVisible || homeGov != null || homeSort.text.trim().isNotEmpty;
      final pBody = <String, dynamic>{
        'category_id': catId,
        'surface': 'home',
        'sort_order': int.tryParse(homeSort.text.trim()) ?? (int.tryParse(sort.text.trim()) ?? 0),
        'is_visible': homeVisible,
        'governorate_id': homeGov,
        'area_id': null,
      };
      if (wantRow) {
        if (homeRow != null) {
          await Api.i.update('food-category-placements', homeRow!['id'] as String, pBody);
        } else {
          await Api.i.create('food-category-placements', pBody);
        }
      } else if (homeRow != null) {
        await Api.i.remove('food-category-placements', homeRow!['id'] as String);
      }
    }, done: 'اتحفظ');
    if (!okSave && mounted) _edit(c, body);
  }

  Future<void> _del(Map<String, dynamic> c) async {
    final n = _counts['${c['id']}'] ?? 0;
    if (!await confirmDialog(context, 'مسح التصنيف "${c['label']}"؟${n > 0 ? ' هيتحذف من $n مطعم.' : ''}',
        ok: 'مسح')) {
      return;
    }
    _guard(() => Api.i.remove('food-categories', c['id'] as String), done: 'اتمسح');
  }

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
        PageHeader('تصنيفات الأكل', actions: [
          IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
          FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('تصنيف أكل')),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: _f,
            onRetry: _load,
            builder: (list) {
              _list = list;
              if (list.isEmpty) return emptyPage('مفيش تصنيفات أكل لسه');
              return ListView(padding: pagePad(context), children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                      'دي الدايرات اللي بتظهر في كاروسيل الرئيسية عند العميل وبتفلتر المطاعم (زي طلبات). مش هي تصنيفات المنتجات جوه منيو كل مطعم - دي من شاشة "المنيو - تصنيفات المنتجات". ربط المطاعم بالتصنيفات بيتعمل من فورم المطعم.',
                      style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                ),
                for (final c in list)
                  Card(
                    child: ResTile(
                      leading: _avatar(c),
                      title: Text('${c['label']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        [
                          if ('${c['name_ar'] ?? ''}' != '${c['label']}' && '${c['name_ar'] ?? ''}'.isNotEmpty)
                            'عرض: ${c['name_ar']}',
                          if ('${c['name_en'] ?? ''}'.isNotEmpty) '${c['name_en']}',
                          'ترتيب ${c['sort_order'] ?? 0}',
                          '${_counts['${c['id']}'] ?? 0} مطعم',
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

/// نفس slugify بتاع السيرفر (admin.ts) حرف بحرف، عشان الاقتراح اللي هنا يطابق اللي بيتولد هناك.
const _arSlugMap = {
  'ا': 'a', 'أ': 'a', 'إ': 'i', 'آ': 'a', 'ء': '', 'ؤ': 'o', 'ئ': 'e',
  'ب': 'b', 'ت': 't', 'ث': 'th', 'ج': 'g', 'ح': 'h', 'خ': 'kh', 'د': 'd',
  'ذ': 'z', 'ر': 'r', 'ز': 'z', 'س': 's', 'ش': 'sh', 'ص': 's', 'ض': 'd',
  'ط': 't', 'ظ': 'z', 'ع': 'a', 'غ': 'gh', 'ف': 'f', 'ق': 'q', 'ك': 'k',
  'ل': 'l', 'م': 'm', 'ن': 'n', 'ه': 'h', 'ة': 'a', 'و': 'w', 'ي': 'y',
  'ى': 'a', 'گ': 'g', 'پ': 'p', 'چ': 'ch', 'ڤ': 'v',
};

String slugifyFoodCat(String name) {
  final b = StringBuffer();
  for (final ch in name.split('')) {
    b.write(_arSlugMap[ch] ?? ch);
  }
  var out = b.toString().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  if (out.length > 50) out = out.substring(0, 50).replaceAll(RegExp(r'-+$'), '');
  if (out.length < 2) out = 'restaurant';
  return out;
}
