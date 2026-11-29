import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class ApiException implements Exception {
  final String code;
  final int status;
  ApiException(this.code, this.status);
  static const _ar = {
    'UNAUTHENTICATED': 'انتهت الجلسة، سجّل الدخول من جديد',
    'FORBIDDEN': 'الحساب ده مش أدمن',
    'INVALID_REQUEST': 'البيانات غير صحيحة',
    'NOT_FOUND': 'مش موجود',
    'ORDER_NOT_FOUND': 'الطلب مش موجود',
    'RATE_LIMITED': 'طلبات كتيرة، استنى شوية',
    'invalid_credentials': 'الإيميل أو كلمة السر غلط',
    'network': 'مفيش اتصال بالسيرفر',
    'UPLOAD_FAILED': 'فشل رفع الصورة',
    'STORAGE_ERROR': 'مشكلة في تخزين الصور',
    'CONFLICT': 'القيمة دي موجودة قبل كده (الكود أو الرابط مكرر)',
    'RESTAURANT_CLOSED': 'المطعم مقفول دلوقتي حسب مواعيد العمل',
    'PAYMENT_METHOD_UNAVAILABLE': 'طريقة الدفع دي مقفولة للمطعم ده',
    'AT_LEAST_ONE_PAYMENT_METHOD': 'لازم طريقة دفع واحدة على الأقل تفضل مفعّلة',
    'INVALID_COUPON': 'الكوبون غير صالح',
    'RESTAURANT_HAS_ORDERS': 'المطعم عليه طلبات، فمينفعش يتمسح نهائي. استخدم الأرشفة.',
    'RESTAURANT_HAS_HISTORY': 'المطعم عليه سجل اشتراكات، فمينفعش يتمسح نهائي. استخدم الأرشفة.',
    'RESET_LINK_EXPIRED': 'اللينك ده منتهي أو اتستخدم قبل كده، اطلب لينك جديد',
    'WEAK_PASSWORD': 'كلمة السر لازم تكون 12 حرف على الأقل',
    'SAME_PASSWORD': 'كلمة السر الجديدة لازم تكون مختلفة عن القديمة',
    'AREA_IN_USE': 'المنطقة مستخدمة في مناطق توصيل، امسحها من هناك الأول.',
    'DISTRICT_IN_USE': 'الحي فيه مناطق، امسح المناطق الأول.',
    'REFERENCED_OR_MISSING': 'فيه بيانات مربوطة بالسجل ده، اتعامل معاها الأول.',
  };
  String get message => _ar[code] ?? 'خطأ: $code';
  @override
  String toString() => message;
}

class Api {
  Api._();
  static final Api i = Api._();

  static void Function()? onSessionExpired;

  String? _token;
  String? _refresh;
  DateTime _exp = DateTime.fromMillisecondsSinceEpoch(0);
  String? email;

  bool get signedIn => _refresh != null;

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    _refresh = p.getString('rt');
    email = p.getString('em');
    if (_refresh != null) {
      try {
        await _doRefresh();
      } on ApiException {
        // session rejected: _doRefresh already logged out
      } catch (_) {
        // network hiccup: keep the saved session, refresh on first request
      }
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    if (_refresh == null) {
      await p.remove('rt');
      await p.remove('em');
    } else {
      await p.setString('rt', _refresh!);
      if (email != null) await p.setString('em', email!);
    }
  }

  void _apply(Map<String, dynamic> j) {
    _token = j['access_token'] as String?;
    _refresh = j['refresh_token'] as String?;
    final ex = (j['expires_in'] as num?)?.toInt() ?? 3000;
    _exp = DateTime.now().add(Duration(seconds: ex - 60));
  }

  Future<void> login(String mail, String pw) async {
    http.Response r;
    try {
      r = await http.post(
        Uri.parse('$supaUrl/auth/v1/token?grant_type=password'),
        headers: {'apikey': anonKey, 'content-type': 'application/json'},
        body: jsonEncode({'email': mail.trim(), 'password': pw}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode != 200) {
      throw ApiException(
          (j['error_code'] ?? j['error'] ?? 'invalid_credentials').toString(),
          r.statusCode);
    }
    _apply(j);
    email = mail.trim();
    await _save();
    // verify admin rights
    try {
      await get('restaurants');
    } on ApiException {
      await logout();
      rethrow;
    }
  }

  /// Sends a password-reset email through Supabase Auth (goes out over the
  /// project's Brevo SMTP). Never reveals whether the email exists: only
  /// network failures and the server rate limit surface as errors.
  Future<void> requestPasswordReset(String mail) async {
    http.Response r;
    try {
      r = await http.post(
        Uri.parse(
            '$supaUrl/auth/v1/recover?redirect_to=${Uri.encodeComponent('https://menue-admin.vercel.app/')}'),
        headers: {'apikey': anonKey, 'content-type': 'application/json'},
        body: jsonEncode({'email': mail.trim()}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode == 429) throw ApiException('RATE_LIMITED', 429);
    if (r.statusCode >= 400) {
      try {
        final j = jsonDecode(r.body) as Map<String, dynamic>;
        if ((j['error_code'] ?? j['error'] ?? '').toString().contains('rate_limit')) {
          throw ApiException('RATE_LIMITED', 429);
        }
      } on ApiException {
        rethrow;
      } catch (_) {}
    }
    // Every other outcome reaches the screen as success, so the response
    // can't reveal whether the email is registered.
  }

  /// Sets a new password with the recovery session that arrived in the URL
  /// fragment of the emailed link, then signs in fresh so the app ends in the
  /// same state as a normal login (valid tokens, admin rights checked).
  Future<void> completePasswordReset({
    required String accessToken,
    required String newPassword,
  }) async {
    http.Response r;
    try {
      r = await http.put(
        Uri.parse('$supaUrl/auth/v1/user'),
        headers: {
          'apikey': anonKey,
          'authorization': 'Bearer $accessToken',
          'content-type': 'application/json',
        },
        body: jsonEncode({'password': newPassword}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode == 401 || r.statusCode == 403 || r.statusCode == 404) {
      throw ApiException('RESET_LINK_EXPIRED', r.statusCode);
    }
    if (r.statusCode >= 400) {
      var c = 'INVALID_REQUEST';
      try {
        final j = jsonDecode(r.body) as Map<String, dynamic>;
        c = (j['error_code'] ?? j['error'] ?? c).toString();
      } catch (_) {}
      if (c == 'same_password') throw ApiException('SAME_PASSWORD', r.statusCode);
      if (c.contains('password')) throw ApiException('WEAK_PASSWORD', r.statusCode);
      throw ApiException(c, r.statusCode);
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final mail = (j['email'] ?? '').toString();
    // Fresh login: picks up valid tokens even if the password change revoked
    // the recovery session, and re-checks admin rights like any login.
    await login(mail, newPassword);
  }

  Future<void> _expire() async {
    await logout();
    onSessionExpired?.call();
  }

  Future<void>? _refreshing;

  /// One refresh at a time: parallel requests share it, so a rotated refresh
  /// token is never used twice (which would end the session).
  Future<void> _doRefresh() => _refreshing ??= _refreshOnce().whenComplete(() => _refreshing = null);

  Future<void> _refreshOnce() async {
    http.Response r;
    try {
      r = await http.post(
      Uri.parse('$supaUrl/auth/v1/token?grant_type=refresh_token'),
      headers: {'apikey': anonKey, 'content-type': 'application/json'},
      body: jsonEncode({'refresh_token': _refresh}),
    );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode != 200) {
      if (r.statusCode >= 500) throw ApiException('network', r.statusCode);
      await _expire();
      throw ApiException('UNAUTHENTICATED', 401);
    }
    _apply(jsonDecode(r.body) as Map<String, dynamic>);
    await _save();
  }

  Future<void> logout() async {
    _cache.clear();
    _token = null;
    _refresh = null;
    await _save();
  }

  // GET cache: identical reads share one request and reuse the answer briefly.
  // Reference data (places, plans) lives longer; any write clears everything.
  final Map<String, ({DateTime at, Future<dynamic> f})> _cache = {};
  static const _stable = {'governorates', 'districts', 'areas', 'plans'};

  void clearCache() => _cache.clear();

  Future<dynamic> _req(String method, String path,
      {Map<String, String>? query, Object? body}) {
    if (method != 'GET') {
      _cache.clear();
      return _reqRaw(method, path, query: query, body: body);
    }
    if (path == 'orders' || path.startsWith('orders')) return _reqRaw(method, path, query: query);
    final key = '$path?${query ?? ''}';
    final hit = _cache[key];
    final ttl = _stable.contains(path) ? const Duration(minutes: 10) : const Duration(seconds: 12);
    if (hit != null && DateTime.now().difference(hit.at) < ttl) return hit.f;
    final f = _reqRaw(method, path, query: query);
    _cache[key] = (at: DateTime.now(), f: f);
    f.catchError((_) {
      if (_cache[key]?.f == f) _cache.remove(key);
      return null;
    });
    return f;
  }

  Future<dynamic> _reqRaw(String method, String path,
      {Map<String, String>? query, Object? body}) async {
    if (_refresh == null) throw ApiException('UNAUTHENTICATED', 401);
    if (_token == null || DateTime.now().isAfter(_exp)) await _doRefresh();
    final uri = Uri.parse('$apiBase/admin/$path')
        .replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    Future<http.Response> send() {
      final h = {
        'authorization': 'Bearer $_token',
        'apikey': anonKey,
        'content-type': 'application/json',
      };
      switch (method) {
        case 'POST':
          return http.post(uri, headers: h, body: jsonEncode(body ?? {}));
        case 'PUT':
          return http.put(uri, headers: h, body: jsonEncode(body ?? {}));
        case 'PATCH':
          return http.patch(uri, headers: h, body: jsonEncode(body ?? {}));
        case 'DELETE':
          return http.delete(uri, headers: h, body: body == null ? null : jsonEncode(body));
        default:
          return http.get(uri, headers: h);
      }
    }

    http.Response r;
    try {
      r = await send();
      if (r.statusCode == 401) {
        await _doRefresh();
        r = await send();
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('network', 0);
    }
    dynamic j;
    try {
      j = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      j = null;
    }
    if (r.statusCode == 401) {
      // The token was rejected even after a refresh: the session is dead, so go back to the login screen.
      await _expire();
      throw ApiException('UNAUTHENTICATED', 401);
    }
    if (r.statusCode >= 400) {
      final c = (j is Map ? j['error'] : null)?.toString() ?? 'HTTP_${r.statusCode}';
      throw ApiException(c, r.statusCode);
    }
    return j;
  }

  Future<List<Map<String, dynamic>>> list(String res,
      {Map<String, String>? query}) async {
    final j = await _req('GET', res, query: query);
    final k = res == 'orders'
        ? 'orders'
        : res == 'payments'
            ? 'payments'
            : res == 'audit-logs'
                ? 'logs'
                : 'items';
    return ((j as Map)[k] as List).cast<Map<String, dynamic>>();
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _req('GET', path, query: query);
  Future<Map<String, dynamic>> create(String res, Map<String, dynamic> body) async =>
      ((await _req('POST', res, body: body)) as Map)['item'] as Map<String, dynamic>;
  Future<Map<String, dynamic>> update(String res, String id, Map<String, dynamic> body) async =>
      ((await _req('PATCH', '$res/$id', body: body)) as Map)['item'] as Map<String, dynamic>;
  Future<void> remove(String res, String id) => _req('DELETE', '$res/$id');
  Future<void> setOrderStatus(String id, String status, {String? reason}) =>
      _req('PATCH', 'orders/$id/status',
          body: {'status': status, if (reason != null && reason.isNotEmpty) 'reason': reason});
  Future<String> rotateCode(String restaurantId) async {
    final j = await _req('POST', 'restaurants/$restaurantId/rotate-code');
    return (j as Map)['code'] as String;
  }

  Future<List<Map<String, dynamic>>> getHours(String rid) async =>
      (((await _req('GET', 'restaurants/$rid/hours')) as Map)['hours'] as List).cast<Map<String, dynamic>>();
  Future<void> putHours(String rid, List<Map<String, dynamic>> hours) =>
      _req('PUT', 'restaurants/$rid/hours', body: {'hours': hours});

  Future<dynamic> post(String path, Map<String, dynamic> body) => _req('POST', path, body: body);
  Future<dynamic> del(String path, Map<String, dynamic> body) => _req('DELETE', path, body: body);

  /// Uploads image bytes to the menu-media bucket and returns the public URL.
  Future<String> uploadImage(String restaurantId, String kind, String ext, List<int> bytes) async {
    final j = await _req('POST', 'uploads', body: {'restaurant_id': restaurantId, 'kind': kind, 'ext': ext}) as Map;
    final r = await http.put(Uri.parse(j['upload_url'] as String),
        headers: {'content-type': j['content_type'] as String, 'x-upsert': 'true'}, body: bytes);
    if (r.statusCode >= 300) throw ApiException('UPLOAD_FAILED', r.statusCode);
    return j['public_url'] as String;
  }
}
