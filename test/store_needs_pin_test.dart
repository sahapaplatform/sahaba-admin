import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/restaurants/state/restaurant_form_cubit.dart';

RestaurantFormDraft _draft() => const RestaurantFormDraft(
      name: 'متجر تجربة',
      phone: '',
      address: '',
      logoUrl: '',
      coverUrl: '',
      branch: '',
      gov: 'الإسكندرية',
      area: '',
      dtMin: '',
      dtMax: '',
      minOrder: '',
      gwFeePct: '',
      gwFeeFixed: '',
      taxPct: '',
      feeBase: '0',
      feePerKm: '0',
      maxKm: '10',
      badgeAr: '',
      badgeEn: '',
      badgeColor: '',
      badgeFg: '',
      chipAr: '',
      chipEn: '',
      chipColor: '',
      chipBg: '',
    );

Future<String?> _errorOf(RestaurantFormCubit c) async {
  try {
    final r = await c.save(_draft(), existing: null);
    return r.error;
  } catch (_) {
    return null; // عدّى التحقق وراح للـAPI
  }
}

void main() {
  test('متجر بيوصّل من غير نقطة: رسالة واضحة بدل خطأ عام', () async {
    final c = RestaurantFormCubit({'name': 'متجر', 'accepts_delivery': true});
    expect(c.state.pin, isNull);
    expect(await _errorOf(c), kStoreNeedsPin);
  });

  test('متجر استلام فقط من غير نقطة: مش بيتوقف على الرسالة دي', () async {
    final c = RestaurantFormCubit({'name': 'متجر', 'accepts_delivery': false});
    expect(await _errorOf(c), isNot(kStoreNeedsPin));
  });

  test('متجر بنقطة: مش بيتوقف على الرسالة دي', () async {
    final c = RestaurantFormCubit({
      'name': 'متجر',
      'accepts_delivery': true,
      'lat': 31.2,
      'lng': 29.9,
    });
    expect(c.state.pin, isNotNull);
    expect(await _errorOf(c), isNot(kStoreNeedsPin));
  });
}
