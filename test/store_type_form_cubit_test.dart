import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/store_types/state/store_type_form_cubit.dart';

StoreTypeFormInputs _i({String ar = 'ماركت', String en = 'Market', String color = '#0F6944', String sort = '2'}) =>
    StoreTypeFormInputs(nameAr: ar, nameEn: en, color: color, sort: sort);

void main() {
  test('تصنيف صحيح بيعدى التحقق وبيبني الجسم بالشكل القديم', () {
    final c = StoreTypeFormCubit(type: {'id': 't1', 'is_active': false, 'image_url': ''});
    expect(c.validate(_i()), isNull);
    final b = c.body(_i(en: '  '));
    expect(b, {
      'name_ar': 'ماركت',
      'name_en': null,
      'image_url': null,
      'color': '#0F6944',
      'sort_order': 2,
      'is_active': false,
    });
  });

  test('اسم فاضي أو لون غلط أو ترتيب مش رقم', () {
    final c = StoreTypeFormCubit();
    expect(c.validate(_i(ar: '  ')), kStoreTypeNameEmpty);
    expect(c.validate(_i(color: '0F6944')), isNotNull);
    expect(c.validate(_i(sort: 'x')), kSortMustBeNumber);
  });

  test('تفعيل/إلغاء التفعيل وحذف الصورة', () {
    final c = StoreTypeFormCubit(type: {'id': 't1', 'image_url': 'https://x/y.png'});
    expect(c.state.hasImage, true);
    c.clearImage();
    expect(c.state.hasImage, false);
    c.setActive(false);
    expect(c.body(_i())['is_active'], false);
  });
}
