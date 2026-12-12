import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/restaurants/state/restaurant_form_cubit.dart';

void main() {
  final govs = <Map<String, dynamic>>[
    {'id': 3, 'name_ar': 'الإسكندرية', 'name_en': 'Alexandria'},
    {'id': 1, 'name_ar': 'القاهرة', 'name_en': 'Cairo'},
  ];
  final areas = <Map<String, dynamic>>[
    {'id': 'area-alex-smouha', 'name_ar': 'سموحة', 'name_en': 'Smouha', 'governorate_id': 3},
    {'id': 'area-cairo-smouha', 'name_ar': 'سموحة', 'name_en': 'Smouha', 'governorate_id': 1},
  ];

  group('governorateIdFor', () {
    test('بيحل الاسم العربي لـid', () {
      expect(governorateIdFor(govs, 'الإسكندرية'), 3);
    });
    test('بيحل الاسم الإنجليزي مهما كان حالة الحروف', () {
      expect(governorateIdFor(govs, 'alexandria'), 3);
    });
    test('اسم مش معروف = القيمة المخزّنة مش null', () {
      expect(governorateIdFor(govs, 'محافظة وهمية', fallback: 3), 3);
    });
    test('نص فاضي = القيمة المخزّنة', () {
      expect(governorateIdFor(govs, '  ', fallback: 1), 1);
    });
  });

  group('areaIdFor', () {
    test('بيختار المنطقة اللي تحت نفس المحافظة', () {
      expect(areaIdFor(areas, 'سموحة', governorateId: 3), 'area-alex-smouha');
      expect(areaIdFor(areas, 'سموحة', governorateId: 1), 'area-cairo-smouha');
    });
    test('اسم مش معروف = القيمة المخزّنة', () {
      expect(areaIdFor(areas, 'منطقة وهمية', governorateId: 3, fallback: 'x'), 'x');
    });
  });
}
