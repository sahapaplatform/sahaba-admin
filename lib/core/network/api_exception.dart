import '../constants/api_errors.dart';

class ApiException implements Exception {
  final String code;
  final int status;

  /// Seconds the server asked us to wait before another try, when it said so.
  final int? waitSeconds;
  ApiException(this.code, this.status, {this.waitSeconds});
  String get message {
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
