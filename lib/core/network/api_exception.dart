import '../constants/api_errors.dart';

class ApiException implements Exception {
  final String code;
  final int status;

  /// Seconds the server asked us to wait before another try, when it said so.
  final int? waitSeconds;

  /// الرسالة العربي اللي السيرفر بيبعتها مع الخطأ (hint) — بتتقال زي ما هي لو موجودة.
  final String? hint;
  ApiException(this.code, this.status, {this.waitSeconds, this.hint});
  static final _arabic = RegExp(r'[\u0600-\u06FF]');
  String get message {
    final h = hint?.trim();
    if (h != null && h.isNotEmpty && _arabic.hasMatch(h)) return h;
    if (code == 'RATE_LIMITED' && waitSeconds != null) return rateLimitText(waitSeconds!);
    // مهلة: الرسالة بتقول الرقم بالظبط بدل «مفيش اتصال» بعد انتظار طويل.
    if (code == 'timeout' && waitSeconds != null) {
      return 'السيرفر ماردّش في $waitSeconds ثانية — جرّب تاني';
    }
    return kApiErrorsAr[code] ?? 'خطأ: $code';
  }
  @override
  String toString() => message;
}
