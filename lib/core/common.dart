import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'api.dart';

const kBrand = Color(0xFFE8590C);

const orderStatuses = [
  'new',
  'confirmed',
  'preparing',
  'ready',
  'out_for_delivery',
  'delivered',
  'cancelled',
];

const statusAr = {
  'new': 'جديد',
  'confirmed': 'تم التأكيد',
  'preparing': 'جاري التحضير',
  'ready': 'جاهز',
  'out_for_delivery': 'في الطريق',
  'delivered': 'تم التسليم',
  'cancelled': 'ملغي',
};

const statusColor = {
  'new': Color(0xFF1971C2),
  'confirmed': Color(0xFF7048E8),
  'preparing': Color(0xFFF08C00),
  'ready': Color(0xFF0CA678),
  'out_for_delivery': Color(0xFF0B7285),
  'delivered': Color(0xFF2F9E44),
  'cancelled': Color(0xFFE03131),
};

const payMethodAr = {'cash': 'كاش', 'card': 'كارت', 'wallet': 'محفظة'};
const payStatusAr = {
  'paid': 'مدفوع',
  'pending': 'في الانتظار',
  'unpaid': 'غير مدفوع',
  'failed': 'فشل',
  'refunded': 'مسترد',
};

num numOf(dynamic v) => v is num ? v : (num.tryParse('$v') ?? 0);

String money(dynamic v) {
  final n = numOf(v);
  final s = n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2);
  return '$s ج.م';
}

String dt(dynamic v) {
  if (v == null) return '-';
  final d = DateTime.tryParse('$v')?.toLocal();
  if (d == null) return '-';
  return DateFormat('yyyy/MM/dd  HH:mm').format(d);
}

String dOnly(dynamic v) {
  if (v == null) return '-';
  final d = DateTime.tryParse('$v')?.toLocal();
  if (d == null) return '-';
  return DateFormat('yyyy/MM/dd').format(d);
}

OverlayEntry? _toastEntry;

/// Message bar drawn in the root overlay, so it is visible above dialogs too.
void toast(BuildContext c, String m, {bool error = false}) {
  final overlay = Overlay.maybeOf(c, rootOverlay: true);
  if (overlay == null) return;
  _toastEntry?.remove();
  final w = math.min(420.0, MediaQuery.of(c).size.width - 32);
  late final OverlayEntry e;
  e = OverlayEntry(
    builder: (ctx) => Positioned(
      left: 0,
      right: 0,
      bottom: 24 + MediaQuery.of(ctx).viewInsets.bottom,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: error ? Colors.red.shade700 : const Color(0xFF323232),
            borderRadius: BorderRadius.circular(10),
            elevation: 6,
            child: Container(
              width: w,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(m, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ),
        ),
      ),
    ),
  );
  _toastEntry = e;
  overlay.insert(e);
  Future.delayed(const Duration(milliseconds: 3500), () {
    if (_toastEntry == e) _toastEntry = null;
    if (e.mounted) e.remove();
  });
}

/// Shows a dialog and, when the user presses save with invalid data, keeps
/// the user's input: it shows [check]'s message and reopens the dialog.
Future<bool?> showDialogChecked(String? Function() check,
    {required BuildContext context, required WidgetBuilder builder}) async {
  while (true) {
    final ok = await showDialog<bool>(context: context, builder: builder);
    if (ok != true) return ok;
    final err = check();
    if (err == null) return true;
    if (context.mounted) toast(context, err, error: true);
  }
}

String errText(Object e) => e is ApiException ? e.message : 'حصل خطأ غير متوقع';

Future<bool> confirmDialog(BuildContext c, String msg, {String ok = 'تأكيد'}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
      ],
    ),
  );
  return r == true;
}

Future<void> copyText(BuildContext c, String t) async {
  await Clipboard.setData(ClipboardData(text: t));
  if (c.mounted) toast(c, 'اتنسخ');
}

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
class Loader<T> extends StatelessWidget {
  final Future<T>? future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  const Loader({super.key, required this.future, required this.builder, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errText(s.error!)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
            ]),
          );
        }
        return builder(s.data as T);
      },
    );
  }
}

Widget emptyState(String t) => Center(
    child: Padding(padding: const EdgeInsets.all(40), child: Text(t, style: const TextStyle(color: Colors.grey))));

/// Restaurant dropdown used by several pages.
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
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: DropdownButtonFormField<String?>(
        initialValue: value,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'المطعم', isDense: true, border: OutlineInputBorder()),
        items: [
          if (allowAll) const DropdownMenuItem<String?>(value: null, child: Text('كل المطاعم')),
          for (final r in restaurants)
            DropdownMenuItem<String?>(value: r['id'] as String, child: Text('${r['name']}')),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
