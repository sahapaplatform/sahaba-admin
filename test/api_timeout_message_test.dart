import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';

/// رسالة المهلة ما تنسبش الفشل للسيرفر: السيرفر بيرد في نص ثانية عادةً،
/// والتعليق على مسار الشبكة. النص لازم يقول إن التحميل خد وقت أطول.
void main() {
  test('رسالة المهلة ما تقولش إن السيرفر ما ردّش', () {
    final e = ApiException('timeout', 0, waitSeconds: 15);
    expect(e.message.contains('السيرفر'), isFalse);
    expect(e.message.contains('وقت أطول'), isTrue);
    expect(e.message.contains('15'), isTrue);
  });
}
