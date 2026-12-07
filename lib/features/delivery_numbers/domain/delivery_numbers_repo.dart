import '../../../core/network/api.dart';
import '../../../core/utils/format.dart';

/// صفحة أرقام التوصيل: صفوف من `public.platform_order_pnl` زي ما السيرفر بعتها.
class DeliveryNumbersData {
  const DeliveryNumbersData({
    required this.rows,
    required this.total,
    required this.hasMore,
    this.govNames = const {},
    this.dataFixAt,
  });
  final List<Map<String, dynamic>> rows;
  final int total;
  final bool hasMore;

  /// id المحافظة → اسمها، عشان الشاشة تعرض «الإسكندرية» بدل «2».
  final Map<String, String> govNames;

  /// وقت ما تصحيح بيانات التسعير نزل. أي أوردر أقدم من كده اتحسب وقتها ببيانات
  /// ناقصة (محافظة فاضية / مسافة صفر)، ورقمه محفوظ في الأوردر — فبيتعلم في الشاشة
  /// بدل ما يبان كأنه الحقيقة الحالية.
  final DateTime? dataFixAt;
}

/// الداتا من `GET admin/delivery-pnl`. الشاشة قراءة بس — مفيش أي PUT من هنا.
abstract class DeliveryNumbersRepo {
  Future<DeliveryNumbersData> load({String? governorate, int limit = 50, int offset = 0});
}

class ApiDeliveryNumbersRepo implements DeliveryNumbersRepo {
  const ApiDeliveryNumbersRepo();

  @override
  Future<DeliveryNumbersData> load({String? governorate, int limit = 50, int offset = 0}) async {
    final j = await Api.i.get('delivery-pnl', query: {
      'limit': '$limit',
      'offset': '$offset',
      if (governorate != null && governorate.isNotEmpty) 'governorate': governorate,
    }) as Map;
    final rows =
        (j['rows'] as List?)?.cast<Map>().map(Map<String, dynamic>.from).toList() ?? const <Map<String, dynamic>>[];
    // أسماء المحافظات من نفس مصدر باقي اللوحة؛ لو فشل النداء بنعرض الرقم زي ما هو.
    var names = const <String, String>{};
    try {
      final g = await Api.i.get('governorates') as Map;
      names = {
        for (final r in (g['governorates'] as List).cast<Map>())
          '${r['id']}': '${r['name_ar'] ?? r['name'] ?? r['id']}',
      };
    } catch (_) {}
    return DeliveryNumbersData(
      rows: rows,
      total: numOf(j['total']).toInt(),
      hasMore: j['has_more'] == true,
      govNames: names,
      dataFixAt: DateTime.tryParse('${j['data_fix_at'] ?? ''}'),
    );
  }
}
