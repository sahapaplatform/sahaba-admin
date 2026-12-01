part of 'restaurants_page.dart';

extension on _RestaurantsPageState {
  Widget _card(RestaurantsData d, Map<String, dynamic> r, Map<String, dynamic>? s, bool expired, String statusText,
      MaterialColor statusColor) {
    final custOpen = r['customer_open'] == true;
    final typeName = d.typeNameOf(r);
    final place = d.place(r);
    final phone = '${r['phone'] ?? ''}';
    final subText = s == null
        ? 'مفيش اشتراك'
        : '${s['plan_name_snapshot']}  •  ${expired ? 'انتهى' : 'ينتهي'} ${dOnly(s['ends_at'])}';
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _details(d, r),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Text('${storeNo(r)}  ${r['name']}'.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.35))),
              const SizedBox(width: 8),
              _pill(statusText, statusColor),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_left, color: Colors.grey),
            ]),
            const SizedBox(height: 8),
            _info(Icons.category_outlined, typeName == null ? 'مفيش تصنيف رئيسي' : 'التصنيف الرئيسي: $typeName',
                color: typeName == null ? Colors.orange.shade800 : null),
            d.catsOf(r).isEmpty
                ? _info(Icons.fastfood_outlined, 'مفيش تصنيف (اختاره من تعديل المتجر)', color: Colors.orange.shade800)
                : _info(Icons.fastfood_outlined, d.catsOf(r).join('  •  ')),
            if (phone.isNotEmpty) _info(Icons.phone_outlined, phone, ltr: true),
            if (place.isNotEmpty) _info(Icons.place_outlined, place),
            _info(Icons.workspace_premium_outlined, subText,
                color: expired ? Colors.red.shade800 : null),
            if (r['is_partner'] == true || r['delivery_by'] == 'sahaba')
              _info(Icons.handshake_outlined,
                  r['is_partner'] == true ? 'شريك: التوصيل والتحصيل بواسطة سحابة' : 'التوصيل بواسطة سحابة',
                  color: kBrand),
            if (r['archived_at'] == null) _warnChips(d, r),
            if (!custOpen && r['archived_at'] == null)
              _info(Icons.visibility_off_outlined, 'مقفول عند العميل', color: Colors.red.shade800),
          ]),
        ),
      ),
    );
  }

  Widget _warnChips(RestaurantsData d, Map<String, dynamic> r) {
    final w = d.warnings(r);
    if (w.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 6, runSpacing: 6, children: [
        for (final t in w)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                border: Border.all(color: const Color(0xFFF59E0B)),
                borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.warning_amber_rounded, size: 15, color: Color(0xFFB45309)),
              const SizedBox(width: 4),
              Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF92400E))),
            ]),
          ),
      ]),
    );
  }

  Widget _pill(String t, MaterialColor c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
        child: Text(t, style: TextStyle(color: c.shade800, fontWeight: FontWeight.w700, fontSize: 12, height: 1.4)),
      );

  Widget _info(IconData i, String t, {bool ltr = false, Color? color}) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(children: [
          Icon(i, size: 16, color: color ?? Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
              child: Text(t,
                  textDirection: ltr ? TextDirection.ltr : null,
                  textAlign: ltr ? TextAlign.right : null,
                  style: TextStyle(fontSize: 13.5, height: 1.5, color: color ?? Colors.grey.shade800))),
        ]),
      );
}
