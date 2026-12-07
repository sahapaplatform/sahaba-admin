/// جلسة الدخول زى ما بترجع من Supabase: توكن الوصول والتجديد ومدة الصلاحية بالثوانى.
class AuthSession {
  final String? accessToken;
  final String? refreshToken;
  final int expiresIn;

  const AuthSession({this.accessToken, this.refreshToken, this.expiresIn = 3000});

  factory AuthSession.fromJson(Map<String, dynamic> j) => AuthSession(
        accessToken: j['access_token'] as String?,
        refreshToken: j['refresh_token'] as String?,
        expiresIn: (j['expires_in'] as num?)?.toInt() ?? 3000,
      );

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'expires_in': expiresIn,
      };
}
