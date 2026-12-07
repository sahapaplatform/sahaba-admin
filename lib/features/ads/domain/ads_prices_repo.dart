import '../../../core/network/api.dart';

/// الواجهة اللى شاشة أسعار الإعلانات بتتكلم بيها مع البيانات.
///
/// الشكل من الـAPI نفسه (migration 103):
///   GET admin/ads/prices →
///     {daily_price, all_daily_price, min_days,
///      categories: [{id, name_ar, daily_price (null = مفيش سعر خاص), effective_price}]}
///   PUT `admin/ads/prices/<category_id>` بـ `{daily_price: 15}` أو `{daily_price: null}` للمسح.
///   سعر «كل التصنيفات» بيتكتب فى platform_settings بمفتاح ads.all_daily_price
///   عن طريق PUT admin/settings (القيمة نص، وفاضية = مفيش سعر مستقل).
abstract class AdsPricesRepo {
  Future<Map<String, dynamic>> prices();
  Future<void> setCategoryPrice(String categoryId, num? price);
  Future<void> setAllPrice(num? price);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiAdsPricesRepo implements AdsPricesRepo {
  const ApiAdsPricesRepo();

  @override
  Future<Map<String, dynamic>> prices() async =>
      (await Api.i.get('ads/prices') as Map).cast<String, dynamic>();

  @override
  Future<void> setCategoryPrice(String categoryId, num? price) async {
    await Api.i.put('ads/prices/$categoryId', {'daily_price': price});
  }

  @override
  Future<void> setAllPrice(num? price) async {
    await Api.i.put('settings', {'ads.all_daily_price': price == null ? '' : numText(price)});
  }

  @override
  void clearCache() => Api.i.clearCache();
}

/// 40.0 → "40" و 12.5 → "12.5": الإعدادات نص، و«40.0» بتترفض لو حاولت تتخزن كرقم.
String numText(num v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';
