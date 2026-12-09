import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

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

/// اللوحة بتتقرا من القاهرة: بنعرض الأوقات بتوقيت `Africa/Cairo` مهما كان توقيت
/// جهاز اللي فاتح (قرار المالك ٩ ديسمبر ٢٠٢٦ — صف 80bc: وقت UTC+11 في سجل
/// العمليات كان بيضلّل). قاعدة الصيف/الشتاء جاية من قاعدة بيانات IANA جوه
/// الحزمة، مش إزاحة ثابتة.
bool _tzReady = false;
tz.Location _cairo() {
  if (!_tzReady) {
    tzdata.initializeTimeZones();
    _tzReady = true;
  }
  return tz.getLocation('Africa/Cairo');
}

/// القيمة جاية من الـAPI كـUTC؛ بنحوّلها للحظة نفسها بتوقيت القاهرة.
String dt(dynamic v) {
  if (v == null) return '-';
  final d = DateTime.tryParse('$v');
  if (d == null) return '-';
  return DateFormat('yyyy/MM/dd  HH:mm').format(tz.TZDateTime.from(d, _cairo()));
}

String dOnly(dynamic v) {
  if (v == null) return '-';
  final d = DateTime.tryParse('$v');
  if (d == null) return '-';
  return DateFormat('yyyy/MM/dd').format(tz.TZDateTime.from(d, _cairo()));
}

