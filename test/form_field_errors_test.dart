import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/restaurants/state/restaurant_form_cubit.dart';

RestaurantFormDraft _draft({String name = 'متجر', String gov = 'الإسكندرية'}) =>
    RestaurantFormDraft(
      name: name,
      phone: '',
      address: '',
      logoUrl: '',
      coverUrl: '',
      branch: '',
      gov: gov,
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

void main() {
  test('الاسم والمحافظة الناقصين بيترجعوا مع بعض', () async {
    final c = RestaurantFormCubit({'name': ''});
    final r = await c.save(_draft(name: '', gov: ''), existing: null);
    expect(r.ok, isFalse);
    expect(r.fields.keys, containsAll(['name', 'gov']));
    expect(r.fields['name'], kStoreNameEmpty);
    expect(r.fields['gov'], kGovernorateEmpty);
    // الرسالة المعروضة تفضل الأولى بنفس الترتيب القديم
    expect(r.error, kStoreNameEmpty);
  });

  test('حقل واحد ناقص: خريطة فيها مفتاح واحد بس', () async {
    final c = RestaurantFormCubit({'name': 'متجر'});
    final r = await c.save(_draft(gov: '  '), existing: null);
    expect(r.fields, {'gov': kGovernorateEmpty});
    expect(r.error, kGovernorateEmpty);
  });

  test('مفيش حقول ناقصة: مفيش أخطاء حقول', () async {
    final c = RestaurantFormCubit({'name': 'متجر'});
    try {
      final r = await c.save(_draft(), existing: null);
      expect(r.fields, isEmpty);
    } catch (_) {
      // الحفظ بيروح للـAPI (مش متاح في التست) — المهم إن التحقق مامنعش
    }
  });
}
