import '../constants/api_errors.dart';

class ApiException implements Exception {
  final String code;
  final int status;

  /// Seconds the server asked us to wait before another try, when it said so.
  final int? waitSeconds;
  ApiException(this.code, this.status, {this.waitSeconds});
  String get message {
    if (code == 'RATE_LIMITED' && waitSeconds != null) return rateLimitText(waitSeconds!);
    return kApiErrorsAr[code] ?? 'خطأ: $code';
  }
  @override
  String toString() => message;
}
