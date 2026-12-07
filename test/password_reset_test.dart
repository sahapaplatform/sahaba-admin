import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/network/api.dart';

void main() {
  group('password reset response handling', () {
    test('200 is a success', () {
      expect(() => throwIfPasswordResetFailed(200, '{}'), returnsNormally);
    });

    test('4xx stays silent so the screen cannot reveal a registered email', () {
      expect(() => throwIfPasswordResetFailed(400, '{"msg":"invalid email"}'), returnsNormally);
      expect(() => throwIfPasswordResetFailed(422, '{"msg":"user not found"}'), returnsNormally);
    });

    test('5xx is reported: the server did not send the mail', () {
      expect(
        () => throwIfPasswordResetFailed(500, '{"msg":"Error sending recovery email"}'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'SEND_FAILED')
            .having((e) => e.message, 'message', contains('تعذّر'))),
      );
      expect(() => throwIfPasswordResetFailed(503, ''), throwsA(isA<ApiException>()));
    });

    test('429 keeps the exact wait the server asked for', () {
      expect(
        () => throwIfPasswordResetFailed(
            429, '{"msg":"For security purposes, you can only request this after 42 seconds."}'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'RATE_LIMITED')
            .having((e) => e.waitSeconds, 'waitSeconds', 42)),
      );
    });
  });
}
