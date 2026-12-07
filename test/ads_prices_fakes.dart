import 'package:sahaba_admin/features/ads/domain/ads_prices_repo.dart';

/// fake لأسعار الإعلانات: بيرجّع الشكل اللى الـAPI بيرجّعه، وبيسجّل كل كتابة.
class FakeAdsPricesRepo implements AdsPricesRepo {
  FakeAdsPricesRepo({Map<String, dynamic>? data}) : data = data ?? kAdsPricesSample;

  final Map<String, dynamic> data;
  final List<String> calls = [];
  Object? failWith;

  @override
  Future<Map<String, dynamic>> prices() async {
    calls.add('prices');
    if (failWith != null) throw failWith!;
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<void> setCategoryPrice(String categoryId, num? price) async {
    calls.add('category $categoryId ${price ?? 'null'}');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> setAllPrice(num? price) async {
    calls.add('all ${price ?? 'null'}');
    if (failWith != null) throw failWith!;
  }

  @override
  void clearCache() => calls.add('clear');
}

/// السعر العام 15، و«كل التصنيفات» 40، ومطاعم لها سعر خاص 20، وحلويات بترجع للعام.
final Map<String, dynamic> kAdsPricesSample = {
  'daily_price': 15,
  'all_daily_price': 40,
  'min_days': 3,
  'categories': [
    {'category_id': 'c1', 'name_ar': 'مطاعم', 'daily_price': 20, 'has_own_price': true},
    {'category_id': 'c2', 'name_ar': 'حلويات', 'daily_price': 15, 'has_own_price': false},
    {'category_id': 'c3', 'name_ar': 'ماركت', 'daily_price': 12.5, 'has_own_price': true},
  ],
};
