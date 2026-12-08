import '../constants/api_errors.dart';

class ApiException implements Exception {
  final String code;
  final int status;

  /// Seconds the server asked us to wait before another try, when it said so.
  final int? waitSeconds;

  /// الرسالة اللي السيرفر بعتها مع الخطأ نفسه (`message`، أو `hint` في بعض المسارات).
  /// بتتقال زي ما هي لو عربية، وبعدها `kApiErrorsAr`، وبعدها نص عام.
  final String? hint;
  ApiException(this.code, this.status, {this.waitSeconds, this.hint});
  static final _arabic = RegExp(r'[\u0600-\u06FF]');
  String get message {
    final h = hint?.trim();
    if (h != null && h.isNotEmpty && _arabic.hasMatch(h)) return h;
    if (code == 'RATE_LIMITED' && waitSeconds != null) return rateLimitText(waitSeconds!);
    // مهلة: بنقول إن التحميل خد وقت أطول، مش إن السيرفر ما ردّش — السيرفر
    // بيرد في نص ثانية عادةً، والتعليق على مسار الشبكة. الرقم بيفضل في النص
    // عشان المستخدم يعرف قد إيه استنى.
    if (code == 'timeout' && waitSeconds != null) {
      return 'التحميل خد وقت أطول من المتوقع ($waitSeconds ثانية) — جرّب تاني';
    }
    // كود مش معروف: لازم تفضل جملة عربي مفهومة، والكود يظهر جواها عشان الدعم
    // يقدر يتتبعه — بس مش «خطأ: CODE» الإنجليزي لوحده (شكوى جولة الاختبار).
    return kApiErrorsAr[code] ??
        'حصل خطأ غير متوقع (كود $code) — لو تكرر، ابعت الكود ده للدعم';
  }
  @override
  String toString() => message;
}
