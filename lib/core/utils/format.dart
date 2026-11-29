import 'package:intl/intl.dart';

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

