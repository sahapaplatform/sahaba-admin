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
  const DeliveryNumbersRepo();

  Future<DeliveryNumbersData> load({String? governorate, int limit = 50, int offset = 0});

  /// كل الصفوف بصفحات. تاب «بالمحافظة» بيجمّع أرقامه من هنا، مش من أول صفحة:
  /// أول صفحة ٥٠ صف من ٣٠٨ كانت بتطلع مجاميع ناقصة (توصيل ٢٤٧ بدل ٣٦٥٠٫٠٢).
  ///
  /// الافتراضي بيلف على [load] لحد ما يجيب [total] صف أو تخلص الصفحات، وبحد
  /// أقصى [maxPages] عشان أي رد غلط ما يعلّقش الشاشة في لفّة لا نهائية.
  Future<DeliveryNumbersData> loadAll({int pageSize = 200, int maxPages = 50}) async {
    final first = await load(limit: pageSize);
    final rows = <Map<String, dynamic>>[...first.rows];
    var page = first;
    var pages = 0;
    while (rows.length < first.total && page.hasMore && pages < maxPages) {
      page = await load(limit: pageSize, offset: rows.length);
      if (page.rows.isEmpty) break;
      rows.addAll(page.rows);
      pages++;
    }
    return DeliveryNumbersData(
      rows: rows,
      total: first.total,
      hasMore: rows.length < first.total,
      govNames: first.govNames,
      dataFixAt: first.dataFixAt,
    );
  }
}

class ApiDeliveryNumbersRepo extends DeliveryNumbersRepo {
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
