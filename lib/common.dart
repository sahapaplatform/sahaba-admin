import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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

void toast(BuildContext c, String m, {bool error = false}) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(m),
      backgroundColor: error ? Colors.red.shade700 : null,
      behavior: SnackBarBehavior.floating,
      width: 420,
    ));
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

class PageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const PageHeader(this.title, {super.key, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Row(children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const Spacer(),
        ...actions,
      ]),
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
