import 'package:intl/intl.dart';

num numOf(dynamic v) => v is num ? v : (num.tryParse('$v') ?? 0);

/// زي [numOf] بس بترجع null لو القيمة فاضية أو مش رقم.
///
/// الـAPI بيرجّع أسعار نص ("15.00") في بعض الشاشات، و`null` معناها «مفيش سعر»
/// مش صفر — فمينفعش numOf (اللي بترجع 0) في المقارنات دي.
num? numOrNull(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  final s = '$v'.trim();
  if (s.isEmpty) return null;
  return num.tryParse(s);
}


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

