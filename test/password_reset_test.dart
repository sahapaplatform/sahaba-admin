import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sahaba_admin/core/network/api.dart';

void main() {
  group('password reset redirect', () {
    const pages = 'https://sahaba-admin.pages.dev/';
    const firebase = 'https://sahaba-admin-app.web.app/';

    test('returns only the exact Pages or Firebase origin', () {
      expect(passwordResetRedirectFor(Uri.parse('${pages}login?ref=1#old')),
          pages);
      expect(passwordResetRedirectFor(Uri.parse('${firebase}login')), firebase);
    });

    test('falls back to Firebase for other origins and non-web callers', () {
      for (final url in [
        'http://sahaba-admin.pages.dev/',
        'https://sahaba-admin.pages.dev:8443/',
        'https://preview.sahaba-admin.pages.dev/',
        'https://sahaba-admin.pages.dev.example.invalid/',
        'https://sahaba-admin.pages.dev@example.invalid/',
        'https://localhost:8080/',
        'file:///tmp/',
        '/login',
      ]) {
        expect(passwordResetRedirectFor(Uri.parse(url)), firebase, reason: url);
      }
    });
  });

  test('recovery request sends redirect_to without sending real mail', () async {
    http.Request? request;
    await http.runWithClient(
      () => Api.i.requestPasswordReset('  qa@example.invalid  '),
      () => MockClient((req) async {
        request = req;
        return http.Response('{}', 200);
      }),
    );
    expect(request?.method, 'POST');
    expect(request?.url.path, '/auth/v1/recover');
    expect(request?.url.queryParameters, {
      'redirect_to': 'https://sahaba-admin-app.web.app/',
    });
    expect(jsonDecode(request!.body), {'email': 'qa@example.invalid'});
  });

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
