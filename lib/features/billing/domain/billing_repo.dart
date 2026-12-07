import '../../../core/network/api.dart';

/// الواجهة اللى التقارير المالية بتتكلم بيها مع البيانات (GET admin/billing?month=YYYY-MM).
abstract class BillingRepo {
  Future<Map<String, dynamic>> month(DateTime month);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiBillingRepo implements BillingRepo {
  const ApiBillingRepo();

  @override
  Future<Map<String, dynamic>> month(DateTime m) async {
    clearCache();
    final key = '${m.year}-${'${m.month}'.padLeft(2, '0')}-01';
    return await Api.i.get('billing', query: {'month': key}) as Map<String, dynamic>;
  }

  @override
  void clearCache() => Api.i.clearCache();
}
