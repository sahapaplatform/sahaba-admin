// خانة تاريخ انتهاء المستند: العرض والقبول بنفس الصيغة، والأرقام العربية
// واللاتينية مقبولة، وأي تاريخ مستحيل بيترفض بدل ما يتصلّح لوحده.
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/utils/format.dart';

void main() {
  test('بيقبل يوم/شهر/سنة بأرقام لاتينية', () {
    expect(parseDateInput('15/11/2026'), DateTime(2026, 11, 15));
  });

  test('بيقبل يوم/شهر/سنة بأرقام عربية', () {
    expect(parseDateInput('١٥/١١/٢٠٢٦'), DateTime(2026, 11, 15));
  });

  test('بيقبل سنة/شهر/يوم زي باقي اللوحة', () {
    expect(parseDateInput('2026/11/15'), DateTime(2026, 11, 15));
    expect(parseDateInput('2026-11-15'), DateTime(2026, 11, 15));
  });

  test('شهر/يوم/سنة مابيعديش', () {
    expect(parseDateInput('12/20/2026'), isNull);
  });

  test('التواريخ المستحيلة بترجع null', () {
    expect(parseDateInput('31/02/2026'), isNull);
    expect(parseDateInput('15/13/2026'), isNull);
    expect(parseDateInput('0/11/2026'), isNull);
    expect(parseDateInput('15/11'), isNull);
    expect(parseDateInput(''), isNull);
  });

  test('العرض بنفس صيغة باقي اللوحة', () {
    expect(formatDateInput(DateTime(2026, 11, 5)), '2026/11/05');
  });

  test('المدى المسموح', () {
    expect(parseDateInput('15/11/2010', minYear: 2016), isNull);
    expect(parseDateInput('15/11/2026', minYear: 2016), DateTime(2026, 11, 15));
  });
}
