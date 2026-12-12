import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/orders/presentation/courier_box.dart';

/// بحث قائمة الإسناد جوه الطلب: بالاسم أو التليفون أو رقم المندوب.
/// أحمد كان بيدوّر في النافذة ومفيش حقل أصلًا (2026-12-09)، فالحقل والفلتر اتضافوا هنا.
void main() {
  final couriers = <Map<String, dynamic>>[
    {'id': 'a', 'courier_number': 1, 'name': 'مندوب تجربة (مؤقت)', 'phone': '01000000099'},
    {'id': 'b', 'courier_number': 375, 'name': 'مندوب تجربة (مؤقت)', 'phone': '01000000098'},
    {'id': 'c', 'courier_number': 759, 'name': 'مندوب تجربة — GPT', 'phone': '01000000097'},
  ];

  test('من غير بحث القايمة كلها زي ما هي', () {
    expect(filterCouriers(couriers, ''), couriers);
    expect(filterCouriers(couriers, '   '), couriers);
  });

  test('البحث بالاسم بيرجّع اللي اسمه فيه الكلمة', () {
    expect(filterCouriers(couriers, 'GPT').map((k) => k['id']), ['c']);
    expect(filterCouriers(couriers, 'تجربة').length, 3);
  });

  test('البحث بالتليفون كامل بيرجّع مندوب واحد', () {
    expect(filterCouriers(couriers, '01000000099').map((k) => k['id']), ['a']);
  });

  test('البحث برقم المندوب', () {
    expect(filterCouriers(couriers, '759').map((k) => k['id']), ['c']);
  });

  test('بحث ملهوش نتيجة بيرجّع قايمة فاضية (الشاشة بتقول مفيش مندوب مطابق)', () {
    expect(filterCouriers(couriers, 'مفيش حاجة كده'), isEmpty);
    expect(filterCouriers(couriers, '01000000099x'), isEmpty);
  });

  test('مسافات زيادة في البحث مبتكسرش المطابقة', () {
    expect(filterCouriers(couriers, '  GPT  ').map((k) => k['id']), ['c']);
  });
}
