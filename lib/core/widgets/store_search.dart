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

/// تطبيع نص البحث: نشيل التشكيل والتطويل، نوحّد أشكال الحروف (أ/إ/آ → ا،
/// ى → ي، ة → ه، ؤ → و، ئ → ي)، ونحوّل الأرقام العربى للاتينى — عشان
/// «الامانه» تلاقى «الأمانة» و«مطعم» تلاقى «مَطعَم».
String normSearch(String s) {
  var t = s.trim().toLowerCase();
  // تشكيل + تطويل
  t = t.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '');
  t = t.replaceAll(RegExp('[أإآٱ]'), 'ا');
  t = t.replaceAll('ى', 'ي');
  t = t.replaceAll('ة', 'ه');
  t = t.replaceAll('ؤ', 'و');
  t = t.replaceAll('ئ', 'ي');
  final digits = StringBuffer();
  for (final ch in t.split('')) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    final a = ar.indexOf(ch);
    final f = fa.indexOf(ch);
    if (a >= 0) {
      digits.write(a);
    } else if (f >= 0) {
      digits.write(f);
    } else {
      digits.write(ch);
    }
  }
  return digits.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// هل المتجر يطابق نص البحث؟ بيطابق رقم المتجر (#12 أو 12)، جزء من الاسم،
/// جزء من التليفون، أو جزء من الـid.
///
/// رقم قصير (لحد رقمين) لازم يطابق رقم المتجر بالظبط عشان مايتخلطش بالتليفون.
/// من ٣ أرقام وطالع بنسمح بجزء من التليفون كمان، لأن الأدمن بيدوّر بتليفون
/// صاحب المتجر.
bool storeMatches(Map<String, dynamic> r, String q) {
  final raw = q.trim();
  if (raw.isEmpty) return true;
  final t = normSearch(raw);
  final digits = t.startsWith('#') ? t.substring(1) : t;
  final onlyDigits = RegExp(r'^[0-9]+$').hasMatch(digits);
  final shortNo = '${r['short_no'] ?? ''}'.trim();
  final phone = '${r['phone'] ?? ''}'.trim();
  final id = '${r['id'] ?? ''}'.trim().toLowerCase();
  final name = normSearch('${r['name'] ?? ''}');

  if (onlyDigits) {
    if (shortNo.isNotEmpty && shortNo == digits) return true;
    if (digits.length >= 3 && phone.contains(digits)) return true;
    if (digits.length >= 4 && id.replaceAll('-', '').contains(digits)) return true;
    return false;
  }
  if (name.contains(t)) return true;
  if (id.contains(t)) return true;
  if (phone.contains(digits)) return true;
  return false;
}

/// فلترة قايمة صفوف كل صف فيها متجر. بنجيب المتجر الكامل من [stores] عشان
/// الاسم والتليفون والرقم، ولو مش موجود بنطابق اللى فى الصف نفسه.
List<Map<String, dynamic>> filterRowsByStore(
  List<Map<String, dynamic>> rows,
  String query,
  List<Map<String, dynamic>> stores, {
  String idKey = 'restaurant_id',
  String nameKey = 'restaurant_name',
}) {
  final q = query.trim();
  if (q.isEmpty) return rows;
  final out = <Map<String, dynamic>>[];
  for (final row in rows) {
    final id = '${row[idKey] ?? ''}'.trim();
    final rowName = normSearch('${row[nameKey] ?? ''}');
    Map<String, dynamic>? store;
    for (final s in stores) {
      if (id.isNotEmpty && '${s['id']}' == id) {
        store = s;
        break;
      }
    }
    // الصف ممكن ميكونش فيه id — بنجيب المتجر بالاسم بالظبط
    if (store == null && rowName.isNotEmpty) {
      for (final s in stores) {
        if (normSearch('${s['name'] ?? ''}') == rowName) {
          store = s;
          break;
        }
      }
    }
    if (store != null) {
      if (storeMatches(store, q)) out.add(row);
      continue;
    }
    final fallback = <String, dynamic>{
      'id': id,
      'name': row[nameKey],
    };
    if (storeMatches(fallback, q)) out.add(row);
  }
  return out;
}
