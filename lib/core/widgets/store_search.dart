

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
