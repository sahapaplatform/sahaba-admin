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


/// أرقام عربية (٠-٩) وفارسية (۰-۹) → لاتينية، وبيشيل علامات الاتجاه المخفية
/// اللي بتيجي مع النص العربي. الإدخال اليدوي للتواريخ بيمر من هنا قبل التحليل.
String toLatinDigits(dynamic raw) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  final s = '${raw ?? ''}';
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r == 0x200e || r == 0x200f || r == 0x061c || r == 0xfeff) continue;
    final c = String.fromCharCode(r);
    final i = ar.indexOf(c);
    if (i >= 0) {
      b.write(i);
      continue;
    }
    final j = fa.indexOf(c);
    b.write(j >= 0 ? j : c);
  }
  return b.toString();
}

/// صيغة العرض الموحّدة لتاريخ في خانة إدخال — نفس صيغة [dOnly] اللي باقي
/// اللوحة بتعرض بيها (سنة/شهر/يوم).
String formatDateInput(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/'
    '${d.day.toString().padLeft(2, '0')}';

/// تاريخ من إدخال المستخدم، أو `null` لو النص مش تاريخ حقيقي.
///
/// بيقبل الصيغتين اللي بيتعاملوا بيها في اللوحة:
///   • سنة/شهر/يوم زي `2026/11/15` أو `2026-11-15` (نفس صيغة [dOnly])
///   • يوم/شهر/سنة زي `15/11/2026` (الصيغة اللي كانت معروضة قبل كده)
/// وبيقبل أرقام عربية وفارسية ولاتينية. تاريخ مستحيل (شهر ٢٠، ٣١ فبراير،
/// سنة برّه المدى) بيرجع `null` — مش بيتصلّح لوحده.
DateTime? parseDateInput(dynamic raw, {int? minYear, int? maxYear}) {
  final s = toLatinDigits(raw).trim();
  if (s.isEmpty) return null;
  final parts = s.split(RegExp(r'[/\-.]'));
  if (parts.length != 3) return null;
  final nums = <int>[];
  for (final p in parts) {
    final t = p.trim();
    if (!RegExp(r'^\d{1,4}$').hasMatch(t)) return null;
    nums.add(int.parse(t));
  }
  int y;
  int m;
  int d;
  if (parts[0].trim().length == 4) {
    y = nums[0];
    m = nums[1];
    d = nums[2];
  } else if (parts[2].trim().length == 4) {
    d = nums[0];
    m = nums[1];
    y = nums[2];
  } else {
    return null;
  }
  if (m < 1 || m > 12 || d < 1) return null;
  if (d > DateTime.utc(y, m + 1, 0).day) return null;
  if (minYear != null && y < minYear) return null;
  if (maxYear != null && y > maxYear) return null;
  return DateTime(y, m, d);
}
