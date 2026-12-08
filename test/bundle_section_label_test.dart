import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';

/// شريط «قسم مش محمّل» بيتكتب عربي، فماينفعش يطبع مفتاح إنجليزي جوه النص.
/// كل مفتاح بيوصل من الـcubit لازم يترجم لاسم عربي، والمجهول ياخد اسم عام.
final _latin = RegExp(r'[A-Za-z]');

void main() {
  const keysFromCubit = [
    'restaurants',
    'items-count',
    'plans',
    'governorates',
    'areas',
    'store-types',
    'food-categories',
    'restaurant-food-categories',
  ];

  test('كل الأقسام اللي بتيجي من الشاشة ليها اسم عربي', () {
    for (final k in keysFromCubit) {
      final label = bundleSectionLabel(k);
      expect(label, isNotEmpty, reason: k);
      expect(_latin.hasMatch(label), isFalse, reason: '$k -> $label');
      expect(label, isNot(k), reason: k);
    }
  });

  test('الأسماء المطلوبة بالنص', () {
    expect(bundleSectionLabel('governorates'), 'المحافظات');
    expect(bundleSectionLabel('areas'), 'المناطق');
    expect(bundleSectionLabel('store-types'), 'أنواع المتاجر');
    expect(bundleSectionLabel('food-categories'), 'تصنيفات الأكل');
    expect(bundleSectionLabel('restaurant-food-categories'), 'تصنيفات المتجر');
    expect(bundleSectionLabel('plans'), 'الباقات');
  });

  test('مفتاح مش في الخريطة بياخد اسم عربي عام مش المفتاح', () {
    expect(bundleSectionLabel('weird-new-resource'), kBundleSectionUnknown);
    expect(_latin.hasMatch(kBundleSectionUnknown), isFalse);
    expect(bundleSectionLabel(''), kBundleSectionUnknown);
  });

  test('المفاتيح المركّبة بتتاخد بالجزء اللي قبل النقطتين', () {
    expect(bundleSectionLabel('governorates:3'), 'المحافظات');
    expect(bundleSectionLabel('unknown:abc'), kBundleSectionUnknown);
  });
}
