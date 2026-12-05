import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../constants/app_strings.dart';
import 'feedback.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(statusAr[status] ?? status,
          style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

bool isNarrow(BuildContext c) => MediaQuery.of(c).size.width < 600;

EdgeInsets pagePad(BuildContext c, {double top = 8}) {
  final h = isNarrow(c) ? 12.0 : 24.0;
  return EdgeInsets.fromLTRB(h, top, h, 24);
}

class PageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const PageHeader(this.title, {super.key, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    final n = isNarrow(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(n ? 12 : 24, n ? 12 : 20, n ? 12 : 24, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
        ],
      ),
    );
  }
}

/// ListTile that moves its action buttons under the text on narrow screens.
class ResTile extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final List<Widget> actions;
  final bool dense;
  final EdgeInsetsGeometry? contentPadding;
  final VoidCallback? onTap;
  const ResTile(
      {super.key,
      this.leading,
      required this.title,
      this.subtitle,
      this.actions = const [],
      this.dense = false,
      this.contentPadding,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    if (!isNarrow(context)) {
      return ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        dense: dense,
        contentPadding: contentPadding,
        onTap: onTap,
        trailing: actions.isEmpty ? null : Row(mainAxisSize: MainAxisSize.min, children: actions),
      );
    }
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: (contentPadding ?? const EdgeInsets.symmetric(horizontal: 12)).resolve(Directionality.of(context)).add(const EdgeInsets.symmetric(vertical: 6)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              DefaultTextStyle.merge(style: Theme.of(context).textTheme.titleMedium, child: title),
              if (subtitle != null)
                DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54), child: subtitle!),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(spacing: 2, runSpacing: 0, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Loads data with loading / error states and a retry button.
///
/// بعد 4 ثواني تحميل بيظهر سطر صغير تحت اللودر، عشان أول فتح بعد النشر (الدالة بتقوم
/// من الأول) ما يبقاش شكله صفحة واقفة وباينة باظت.
class Loader<T> extends StatefulWidget {
  final Future<T>? future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  const Loader({super.key, required this.future, required this.builder, required this.onRetry});
  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _startSlowTimer();
  }

  @override
  void didUpdateWidget(Loader<T> old) {
    super.didUpdateWidget(old);
    if (old.future != widget.future) {
      _slowTimer?.cancel();
      _slow = false;
      _startSlowTimer();
    }
  }

  void _startSlowTimer() {
    _slowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: widget.future,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(),
              if (_slow) ...[
                const SizedBox(height: 14),
                Text('لسه بنحمّل… أول تحميل بعد النشر ممكن ياخد لحظات',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
              ],
            ]),
          );
        }
        if (s.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errText(s.error!)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: widget.onRetry, child: const Text('إعادة المحاولة')),
            ]),
          );
        }
        return widget.builder(s.data as T);
      },
    );
  }
}

Widget emptyState(String t) => Center(
    child: Padding(padding: const EdgeInsets.all(40), child: Text(t, style: const TextStyle(color: Colors.grey))));

/// Full-height empty state for a screen body: it still scrolls, so the
/// pull-down refresh keeps working on a screen with nothing on it yet.
Widget emptyPage(String t) => LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            ),
          ),
        ),
      ),
    );

/// Pull the screen down (a finger on a phone, or a mouse drag on a computer)
/// to reload it. [onRefresh] should clear the GET cache and await the screen's
/// own reload, so the spinner stays until the new data is in.
class PullToRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  const PullToRefresh({super.key, required this.onRefresh, required this.child});
  @override
  Widget build(BuildContext context) => RefreshIndicator(
        color: kBrand,
        backgroundColor: Colors.white,
        onRefresh: onRefresh,
        child: child,
      );
}

/// رقم المتجر القصير (#12) أو فاضي لو مش موجود.
String storeNo(Map<String, dynamic>? r) {
  final n = r?['short_no'];
  return n == null ? '' : '#$n';
}

/// اسم المتجر مع رقمه، عشان متجرين بنفس الاسم يتفرقوا.
String storeLabel(Map<String, dynamic> r) {
  final n = storeNo(r);
  return n.isEmpty ? '${r['name']}' : '$n · ${r['name']}';
}

/// هل المتجر يطابق نص البحث؟ الرقم (12 أو #12) أو جزء من الاسم أو التليفون.
bool storeMatches(Map<String, dynamic> r, String q) {
  final t = q.trim().toLowerCase();
  if (t.isEmpty) return true;
  final digits = t.startsWith('#') ? t.substring(1) : t;
  // رقم قصير (لحد 4 أرقام) = رقم متجر بالظبط، ومايتخلطش مع التليفون أو الاسم.
  if (RegExp(r'^\d{1,4}$').hasMatch(digits)) return '${r['short_no']}' == digits;
  return '${r['name'] ?? ''}'.toLowerCase().contains(t) || '${r['phone'] ?? ''}'.contains(t);
}

/// خانة بحث موحدة فوق القوايم.
class SearchBox extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final double width;
  const SearchBox({super.key, required this.hint, required this.onChanged, this.width = 260});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: TextField(
          onChanged: onChanged,
          decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              border: const OutlineInputBorder()),
        ),
      );
}

/// اختيار متجر بالبحث: اكتب رقم المتجر (#12) أو جزء من اسمه أو تليفونه.
class RestaurantPicker extends StatelessWidget {
  final List<Map<String, dynamic>> restaurants;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool allowAll;
  const RestaurantPicker(
      {super.key,
      required this.restaurants,
      required this.value,
      required this.onChanged,
      this.allowAll = true});

  Future<void> _open(BuildContext context) async {
    final picked = await showDialog<({String? id})>(
      context: context,
      builder: (ctx) {
        var q = '';
        return StatefulBuilder(builder: (ctx, set) {
          final shown = restaurants.where((r) => storeMatches(r, q)).take(50).toList();
          return AlertDialog(
            title: const Text('اختيار المتجر'),
            content: SizedBox(
              width: 420,
              height: 420,
              child: Column(children: [
                TextField(
                  autofocus: true,
                  onChanged: (v) => set(() => q = v),
                  decoration: const InputDecoration(
                      hintText: 'اكتب رقم المتجر أو اسمه أو تليفونه',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(children: [
                    if (allowAll && q.trim().isEmpty)
                      ListTile(
                          dense: true,
                          title: const Text('كل المتاجر'),
                          onTap: () => Navigator.pop(ctx, (id: null))),
                    for (final r in shown)
                      ListTile(
                          dense: true,
                          title: Text(storeLabel(r)),
                          selected: r['id'] == value,
                          onTap: () => Navigator.pop(ctx, (id: r['id'] as String))),
                    if (shown.isEmpty)
                      const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('مفيش متجر بالرقم أو الاسم ده', style: TextStyle(color: Colors.grey))),
                  ]),
                ),
              ]),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء'))],
          );
        });
      },
    );
    if (picked != null) onChanged(picked.id);
  }

  @override
  Widget build(BuildContext context) {
    final cur = restaurants.where((r) => r['id'] == value);
    final label = cur.isEmpty ? (allowAll ? 'كل المتاجر' : 'اختار متجر') : storeLabel(cur.first);
    return SizedBox(
      width: 260,
      child: OutlinedButton.icon(
        onPressed: () => _open(context),
        icon: const Icon(Icons.search, size: 18),
        label: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
      ),
    );
  }
}

/// بطاقة رقم إحصائي (قيمة كبيرة + عنوان صغير + أيقونة). مشتركة بين الرئيسية والتقارير المالية -
/// أي شاشة فيها ملخص أرقام تستخدمها بدل ما تخترع كارت جديد.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final String? tip;
  const StatCard({super.key, required this.label, required this.value, required this.icon, this.color, this.onTap, this.tip});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isNarrow(context) ? (MediaQuery.of(context).size.width - 38) / 2 : 230,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: (color ?? kBrand).withValues(alpha: 0.12),
                child: Icon(icon, color: color ?? kBrand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, maxLines: 1, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  Row(children: [
                    Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 13))),
                    if (tip != null && tip!.isNotEmpty) infoTip(tip!),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// أيقونة "؟" صغيرة جنب العنوان بتفتح الشرح الكامل عند الضغط (قاعدة أحمد ٢ ديسمبر:
/// أي شرح طويل يدخل في تول تب، وعند الحقل يفضل اختصار بسيط بس عشان الـ UI مايبهدلش).
/// اتعممت من forms.dart عشان الكروت والأقسام (مش بس الحقول) تقدر تستخدمها.
Widget infoTip(String text) => Builder(builder: (context) => Tooltip(
      message: text,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 8),
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(maxWidth: 300),
      textStyle: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily ?? 'Cairo',
          fontFamilyFallback: const ['Cairo', 'Noto Sans Arabic'],
          fontSize: 12.5,
          height: 1.6,
          color: Colors.white),
      decoration: BoxDecoration(color: const Color(0xF0333333), borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade600, width: 1.3)),
          child: Text('؟', style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w800, color: Colors.grey.shade700)),
        ),
      ),
    ));

/// قسم قابل للطي (عنوان + أيقونة + تلميح تول تب + سهم طي) — لغة التصميم المشتركة للفورمز وشاشات التقارير.
/// اتنقل من فورم الخصومات لما الشاشات التانية احتاجته. children positional.
/// استخدم collapsed=true لو القسم طويل ومش محوري، و step لترقيم الخطوات في الفورمز.
class DSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  final bool collapsed;
  final List<Widget> children;
  const DSection(this.title, this.icon, this.children, {super.key, this.hint, this.step, this.collapsed = false});
  @override
  State<DSection> createState() => _DSectionState();
}

class _DSectionState extends State<DSection> {
  late bool _open = !widget.collapsed;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: _open ? const EdgeInsets.fromLTRB(14, 12, 14, 6) : const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7E1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              if (widget.step != null) ...[
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                  child: Text('${widget.step}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
                const SizedBox(width: 8),
              ],
              Icon(widget.icon, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800))),
              if (widget.hint != null) infoTip(widget.hint!),
              Icon(_open ? Icons.expand_less : Icons.expand_more, color: Colors.grey.shade600),
            ]),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 12),
          ...widget.children,
        ],
      ]),
    );
  }
}
