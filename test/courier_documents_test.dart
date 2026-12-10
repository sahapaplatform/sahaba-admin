import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_labels.dart';

/// مستندات المندوب اختيارية: الحالة بتتحسب من تاريخ الانتهاء بس، ومفيش أي بلوك.
void main() {
  final today = DateTime(2026, 12, 10);

  test('ساري: انتهاء بعيد', () {
    expect(docStatus('2027-06-30', today: today), DocStatus.valid);
  });

  test('قرب ينتهي: ١٤ يوم أو أقل', () {
    expect(docStatus('2026-12-24', today: today), DocStatus.expiring);
    expect(docStatus('2026-12-19', today: today), DocStatus.expiring);
    expect(docStatus('2026-12-25', today: today), DocStatus.valid);
  });

  test('منتهي: التاريخ عدّى', () {
    expect(docStatus('2026-11-15', today: today), DocStatus.expired);
  });

  test('من غير تاريخ انتهاء = مفيش حالة (مش منتهي)', () {
    expect(docStatus(null, today: today), isNull);
    expect(docStatus('', today: today), isNull);
    expect(docStatus('مش تاريخ', today: today), isNull);
  });

  test('بيقرا شكل السيرفر الكامل (ISO مع وقت)', () {
    expect(docStatus('2026-12-19T00:00:00.000Z', today: today), DocStatus.expiring);
  });

  test('أسوأ حالة في القايمة', () {
    expect(worstDocStatus(const [], today: today), isNull);
    expect(
      worstDocStatus(const [
        {'type': 'national_id', 'expires_on': '2027-06-30'},
        {'type': 'driving_license', 'expires_on': '2026-12-19'},
      ], today: today),
      DocStatus.expiring,
    );
    expect(
      worstDocStatus(const [
        {'type': 'national_id', 'expires_on': '2026-11-15'},
        {'type': 'driving_license', 'expires_on': '2026-12-19'},
      ], today: today),
      DocStatus.expired,
    );
  });

  test('المستندات المحتاجة متابعة بس (منتهي أو قرب ينتهي)', () {
    final need = docsNeedingAttention(const [
      {'type': 'national_id', 'expires_on': '2027-06-30'},
      {'type': 'driving_license', 'expires_on': '2026-12-19'},
      {'type': 'vehicle_license', 'expires_on': '2026-11-15'},
    ], today: today);
    expect(need.map((d) => d['type']).toList(), ['driving_license', 'vehicle_license']);
  });

  test('مندوب من غير مستندات: مفيش شريحة ولا تنبيه', () {
    expect(courierDocsStatus(const {'documents': []}, today: today), isNull);
    expect(courierDocsStatus(const {}, today: today), isNull);
  });

  test('أسماء الأنواع ونوع المركبة بالعربي', () {
    expect(docTypeLabel('national_id'), isNotEmpty);
    expect(vehicleTypeLabel('motorcycle'), isNotEmpty);
    expect(vehicleTypeLabel(null), isNotEmpty);
    expect(kCourierDocTypes.length, 3);
  });
}
