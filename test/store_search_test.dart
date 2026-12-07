import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';

/// بحث المتاجر: اسم أو رقم أو تليفون، ويتحمّل اختلاف رسم الحروف العربية.
void main() {
  final store = <String, dynamic>{
    'id': '8f3c1d2e-4a5b-6c7d-8e9f-0a1b2c3d4e5f',
    'short_no': 12,
    'name': 'مطعم الأمانة',
    'phone': '01001234567',
  };

  test('جزء من الاسم بيطابق حتى لو الحروف مكتوبة بشكل تانى', () {
    expect(storeMatches(store, 'الامانه'), isTrue); // أ → ا، ة → ه
    expect(storeMatches(store, 'أمانة'), isTrue);
    expect(storeMatches(store, 'مطعم'), isTrue);
    expect(storeMatches(store, 'المطعم'), isFalse);
  });

  test('جزء من رقم المتجر أو الـid', () {
    expect(storeMatches(store, '12'), isTrue);
    expect(storeMatches(store, '#12'), isTrue);
    expect(storeMatches(store, '4a5b'), isTrue);
    expect(storeMatches(store, '8f3c1d2e'), isTrue);
  });

  test('جزء من تليفون صاحب المتجر', () {
    expect(storeMatches(store, '0012345'), isTrue);
    expect(storeMatches(store, '0100'), isTrue);
    expect(storeMatches(store, '0111'), isFalse);
  });

  test('بحث مالوش نتيجة', () {
    expect(storeMatches(store, 'زززز'), isFalse);
    expect(storeMatches(store, '999'), isFalse);
  });

  test('فلترة قايمة حملات بالمتجر: بالاسم، بالتليفون، ومن غير نتيجة', () {
    final stores = <Map<String, dynamic>>[
      {'id': 'r1', 'short_no': 7, 'name': 'برجر هاوس', 'phone': '01001112223'},
      {'id': 'r2', 'short_no': 9, 'name': 'كشري التحرير', 'phone': '01119876543'},
    ];
    final rows = <Map<String, dynamic>>[
      {'id': 'cp1', 'restaurant_id': 'r1', 'restaurant_name': 'برجر هاوس'},
      {'id': 'cp2', 'restaurant_id': 'r2', 'restaurant_name': 'كشري التحرير'},
    ];

    expect(filterRowsByStore(rows, '', stores).length, 2);
    expect(filterRowsByStore(rows, 'برجر', stores).single['id'], 'cp1');
    expect(filterRowsByStore(rows, '9876', stores).single['id'], 'cp2');
    expect(filterRowsByStore(rows, '9', stores).single['id'], 'cp2');
    expect(filterRowsByStore(rows, 'زززز', stores), isEmpty);
  });

  test('صف من غير id بيتطابق بالاسم مع المتجر عشان التليفون يشتغل', () {
    final stores = <Map<String, dynamic>>[
      {'id': 'r2', 'short_no': 9, 'name': 'كشري التحرير', 'phone': '01119876543'},
    ];
    final rows = <Map<String, dynamic>>[
      {'id': 'cp2', 'restaurant_name': 'كشري التحرير'},
    ];
    expect(filterRowsByStore(rows, '9876', stores).length, 1);
  });
}
