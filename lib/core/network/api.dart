import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../constants/app_strings.dart';
import '../models/auth_session.dart';
import 'api_exception.dart';
export 'api_exception.dart';
import 'concurrency_gate.dart';



const _firebaseAdminOrigin = 'https://sahaba-admin-app.web.app';
const _allowedPasswordResetOrigins = {
  _firebaseAdminOrigin,
  'https://sahaba-admin.pages.dev',
};

/// Recovery links go only to a known production admin origin. Keep the
/// existing Firebase destination for local, preview and non-web callers.
String passwordResetRedirectFor(Uri pageUri) {
  if (pageUri.scheme == 'https' &&
      pageUri.hasAuthority &&
      pageUri.userInfo.isEmpty) {
    final origin = pageUri.origin;
    if (_allowedPasswordResetOrigins.contains(origin)) return '$origin/';
  }
  return '$_firebaseAdminOrigin/';
}

/// The "you can only request this after N seconds" wait Supabase sends with a
/// 429, read from the body so the screen can name the exact time to wait.
int? waitSecondsFrom(String body) {
  try {
    final j = jsonDecode(body) as Map<String, dynamic>;
    final msg = '${j['msg'] ?? j['message'] ?? ''}';
    final m = RegExp(r'after (\d+) seconds').firstMatch(msg);
    if (m != null) return int.parse(m.group(1)!);
  } catch (_) {}
  return null;
}

/// Decides what a password-reset response means, without touching the network.
///
/// 4xx stays silent on purpose: telling the caller "that email isn't
/// registered" would let anyone probe for admin addresses. 5xx means the
/// server itself failed to send (SMTP down, auth misconfigured), which the
/// admin has to see or they sit waiting for a mail that never comes.
void throwIfPasswordResetFailed(int statusCode, String body) {
  if (statusCode == 429) {
    throw ApiException('RATE_LIMITED', 429, waitSeconds: waitSecondsFrom(body));
  }
  if (statusCode >= 400 && statusCode < 500) {
    try {
      final j = jsonDecode(body) as Map<String, dynamic>;
      if ((j['error_code'] ?? j['error'] ?? '').toString().contains('rate_limit')) {
        throw ApiException('RATE_LIMITED', 429, waitSeconds: waitSecondsFrom(body));
      }
    } on ApiException {
      rethrow;
    } catch (_) {}
  }
  if (statusCode >= 500) {
    throw ApiException('SEND_FAILED', statusCode);
  }
}

/// مهل الشبكة في مكان واحد: الافتراضى لكل القراءات، ومسار حرج (شاشة أولى
/// المستخدم واقف قدامها) بمهلة قصيرة ومحاولة واحدة عشان تفشل بسرعة وتقول السبب.
class NetworkLimits {
  const NetworkLimits._();
  static const Duration get = Duration(seconds: 45);
  static const int getAttempts = 2;
  static const Duration critical = Duration(seconds: 15);
  static const int criticalAttempts = 1;

  /// ميزانية قوايم الشاشات: قبل كده list كان بياخد الافتراضي 45 ثانية ×
  /// محاولتين = 90 ثانية سبينر مفتوح قبل ما تظهر أي رسالة.
  /// 20 × 2 = 40 ثانية أقصى انتظار، وبعدها خطأ واضح فيه رقم المهلة.
  static const Duration list = Duration(seconds: 20);
  static const int listAttempts = 2;
}

class Api {
  Api._();
  static final Api i = Api._();

  /// سقف النداءات المتوازية على الـAPI (پول السيرفر ٨ اتصالات).
  /// شاشة المتاجر كانت بتضرب ٩ نداءات مرة واحدة، واللي مايلاقيش اتصال كان بيعلّق
  /// لحد ما الـinvocation يموت — السجل السيرفر بيوريهم `in_flight` والعميل 546.
  static final ConcurrencyGate gate = ConcurrencyGate(4);

  static void Function()? onSessionExpired;

  /// بيتنادى لما أى نداء أدمن يرد 401 MFA_REQUIRED (الجلسة سليمة بس محتاجة
  /// خطوة تحقق تانية). التطبيق بيربطه مرة واحدة عشان يفتح شاشة الكود/التفعيل.
  static void Function()? onMfaRequired;

  String? _token;
  String? _refresh;
  DateTime _exp = DateTime.fromMillisecondsSinceEpoch(0);
  String? email;

  bool get signedIn => _refresh != null;

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    _refresh = p.getString('rt');
    // The admin's email address is not needed to restore a session, so it is
    // not kept on disk; purge any copy older builds left in plaintext storage.
    await p.remove('em');
    // التوكن المخزّن بيتعاد استخدامه طول ما هو صالح. قبل كده كان كل تحميل
    // صفحة بيستنى refresh_token قبل ما يبعت أول طلب (قِيس 2.2 ثانية على
    // الشبكة الحقيقية) والصفحة بتفضل فاضية. لو التوكن بايظ أو منتهي، أول
    // 401 في _reqRaw بيعمل refresh ويعيد الطلب، فمفيش خطر من إعادة الاستخدام.
    final savedToken = p.getString('at');
    final savedExp = p.getInt('ex') ?? 0;
    if (_refresh != null && savedToken != null && savedToken.isNotEmpty && savedExp > DateTime.now().millisecondsSinceEpoch) {
      _token = savedToken;
      _exp = DateTime.fromMillisecondsSinceEpoch(savedExp);
      return;
    }
    if (_refresh != null) {
      try {
        await _refreshWithinBudget();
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
      await p.remove('at');
      await p.remove('ex');
    } else {
      await p.setString('rt', _refresh!);
      if (_token == null) {
        await p.remove('at');
        await p.remove('ex');
      } else {
        await p.setString('at', _token!);
        await p.setInt('ex', _exp.millisecondsSinceEpoch);
      }
    }
    // The prefs cache in this tab never sees a write made by another tab, so
    // the token is mirrored into shared browser storage where both tabs read
    // it. Wired in main(); null off the web, where there is no second tab.
    await crossTabWrite?.call(_mirrorKey, _refresh);
  }

  void _apply(Map<String, dynamic> j) {
    final s = AuthSession.fromJson(j);
    _token = s.accessToken;
    _refresh = s.refreshToken;
    _exp = DateTime.now().add(Duration(seconds: s.expiresIn - 60));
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
          r.statusCode,
          hint: (j['message'] ?? j['hint'])?.toString());
    }
    _apply(j);
    email = mail.trim();
    await _save();
    // A verified second factor leaves this password-only session at aal1, which
    // the admin API refuses. The rights check then waits until the code is
    // answered, so the login screen can show the code step instead of an error.
    if (await pendingMfaFactor() != null) return;
    await verifyAdmin();
  }

  /// Confirms the session belongs to an admin. The admin API is the authority;
  /// a refused session is dropped so the app never keeps a half-valid login.
  Future<void> verifyAdmin() async {
    try {
      await get('restaurants');
    } on ApiException catch (e) {
      // MFA_REQUIRED مش جلسة بايظة: الحساب محتاج خطوة تحقق تانية، فمنطردوش الأدمن.
      if (e.code == 'MFA_REQUIRED') rethrow;
      // انقطاع الشبكة (أو خطأ 5xx من السيرفر) مش دليل إن الجلسة بايظة:
      // بنسيب الجلسة والشاشة تعرض «حاول تاني» بدل ما نطرد الأدمن لشاشة الدخول.
      if (e.code == 'network' || e.status >= 500) rethrow;
      await logout();
      rethrow;
    }
  }

  /// Sends a password-reset email through Supabase Auth (goes out over the
  /// project's Brevo SMTP). Never reveals whether the email exists: a 4xx
  /// (unknown address, bad body) still reaches the screen as success. Only a
  /// server-side failure (5xx, so SMTP really did not send) or no response at
  /// all is reported, and both say the same thing so nothing leaks.
  Future<void> requestPasswordReset(String mail) async {
    http.Response r;
    try {
      r = await http.post(
        Uri.parse('$supaUrl/auth/v1/recover').replace(
          queryParameters: {'redirect_to': passwordResetRedirectFor(Uri.base)},
        ),
        headers: {'apikey': anonKey, 'content-type': 'application/json'},
        body: jsonEncode({'email': mail.trim()}),
      );
    } catch (_) {
      // No response at all: the mail definitely did not go out.
      throw ApiException('SEND_FAILED', 0);
    }
    throwIfPasswordResetFailed(r.statusCode, r.body);
  }

  /// Sets a new password with the recovery session that arrived in the URL
  /// fragment of the emailed link, then signs in fresh so the app ends in the
  /// same state as a normal login (valid tokens, admin rights checked).
  Future<void> completePasswordReset({
    required String accessToken,
    required String newPassword,
    String? mfaCode,
  }) async {
    // حساب عليه تحقق بخطوتين بيرفض الحفظ من جلسة aal1 (401 insufficient_aal).
    // دى مش لينك منتهى: بنرفع الجلسة بكود الـ٦ أرقام الأول وبعدين نكتب كلمة السر.
    var token = accessToken;
    if (mfaCode != null) {
      final factorId = await recoveryMfaFactor(accessToken);
      if (factorId == null) throw ApiException('MFA_FAILED', 401);
      token = await elevateRecoverySession(
          accessToken: accessToken, factorId: factorId, code: mfaCode);
    }
    http.Response r;
    try {
      r = await http.put(
        Uri.parse('$supaUrl/auth/v1/user'),
        headers: {
          'apikey': anonKey,
          'authorization': 'Bearer $token',
          'content-type': 'application/json',
        },
        body: jsonEncode({'password': newPassword}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode == 401 || r.statusCode == 403) {
      // 401 هنا ليها معنيين مختلفين خالص: جلسة aal1 محتاجة كود، أو توكن بايظ.
      if (_needsAal2(r.body)) throw ApiException('MFA_NEEDED', r.statusCode);
      throw ApiException('RESET_LINK_EXPIRED', r.statusCode);
    }
    if (r.statusCode == 404) throw ApiException('RESET_LINK_EXPIRED', r.statusCode);
    if (r.statusCode >= 500) throw ApiException('SERVER_ERROR', r.statusCode);
    if (r.statusCode >= 400) {
      var c = 'INVALID_REQUEST';
      String? msg;
      try {
        final j = jsonDecode(r.body) as Map<String, dynamic>;
        c = (j['error_code'] ?? j['error'] ?? c).toString();
        msg = (j['message'] ?? j['hint'])?.toString();
      } catch (_) {}
      if (c == 'same_password') throw ApiException('SAME_PASSWORD', r.statusCode, hint: msg);
      if (c.contains('password')) throw ApiException('WEAK_PASSWORD', r.statusCode, hint: msg);
      throw ApiException(c, r.statusCode, hint: msg);
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final mail = (j['email'] ?? '').toString();
    // Fresh login: picks up valid tokens even if the password change revoked
    // the recovery session, and re-checks admin rights like any login.
    await login(mail, newPassword);
    // الكود اللى الأدمن كتبه لسه بيصلح للجلسة الجديدة، فبنكمّل بيه على طول
    // بدل ما نطلب نفس الكود تانى. لو نافذته قفلت، بوابة التحقق هتطلبه من جديد
    // وكلمة السر محفوظة خلاص.
    if (mfaCode != null) {
      try {
        final f = await pendingMfaFactor();
        if (f != null) await mfaVerify(f, mfaCode);
      } on ApiException {
        // مش مشكلة: الشاشة اللى بعد كده هى اللى بتطلب كود جديد.
      }
    }
  }

  /// هل 401 من حفظ كلمة السر معناها «محتاج جلسة aal2» مش «اللينك منتهى»؟
  /// GoTrue بيرجّع `insufficient_aal` ورسالة فيها AAL2.
  static bool _needsAal2(String body) {
    final b = body.toLowerCase();
    return b.contains('insufficient_aal') || b.contains('aal2') || b.contains('mfa');
  }

  /// العامل المفعّل على حساب صاحب لينك الاستعادة، بالـrecovery token نفسه
  /// (مش جلسة التطبيق). null يعنى مفيش عامل مفعّل على الحساب.
  Future<String?> recoveryMfaFactor(String accessToken) async {
    http.Response r;
    try {
      r = await http.get(
        Uri.parse('$supaUrl/auth/v1/user'),
        headers: {
          'apikey': anonKey,
          'authorization': 'Bearer $accessToken',
          'content-type': 'application/json',
        },
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode >= 500) throw ApiException('SERVER_ERROR', r.statusCode);
    // 401/403 هنا معناها توكن اللينك نفسه بايظ أو منتهى، مش مشكلة تحقق بخطوتين:
    // الشاشة لازم تقول «اطلب لينك جديد» بدل «جرّب تانى» اللى مش هيفيد.
    if (r.statusCode == 401 || r.statusCode == 403) {
      throw ApiException('RESET_LINK_EXPIRED', r.statusCode);
    }
    if (r.statusCode != 200) return null;
    try {
      final j = jsonDecode(r.body);
      final fs = j is Map ? j['factors'] : null;
      if (fs is! List) return null;
      for (final f in fs) {
        if (f is Map && f['status'] == 'verified' && f['id'] is String) {
          return f['id'] as String;
        }
      }
    } catch (_) {}
    return null;
  }

  /// بيرفع جلسة الاستعادة لـaal2 بكود الـ٦ أرقام ويرجّع الـaccess token الجديد.
  /// مش بيلمس جلسة التطبيق: التوكنات دى بتاعة صاحب اللينك، مش بتاعة الجهاز.
  Future<String> elevateRecoverySession({
    required String accessToken,
    required String factorId,
    required String code,
  }) async {
    final h = {
      'apikey': anonKey,
      'authorization': 'Bearer $accessToken',
      'content-type': 'application/json',
    };
    http.Response ch;
    try {
      ch = await http.post(
        Uri.parse('$supaUrl/auth/v1/factors/$factorId/challenge'),
        headers: h,
        body: '{}',
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (ch.statusCode >= 500) throw ApiException('SERVER_ERROR', ch.statusCode);
    if (ch.statusCode != 200) throw ApiException('MFA_FAILED', ch.statusCode);
    String? cid;
    try {
      final j = jsonDecode(ch.body);
      cid = j is Map ? j['id'] as String? : null;
    } catch (_) {}
    if (cid == null) throw ApiException('MFA_FAILED', ch.statusCode);
    http.Response v;
    try {
      v = await http.post(
        Uri.parse('$supaUrl/auth/v1/factors/$factorId/verify'),
        headers: h,
        body: jsonEncode({'challenge_id': cid, 'code': code.trim()}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (v.statusCode == 400 || v.statusCode == 403 || v.statusCode == 422) {
      throw ApiException('MFA_CODE_WRONG', v.statusCode);
    }
    if (v.statusCode >= 500) throw ApiException('SERVER_ERROR', v.statusCode);
    if (v.statusCode != 200) throw ApiException('MFA_FAILED', v.statusCode);
    String? t;
    try {
      final j = jsonDecode(v.body);
      t = j is Map ? j['access_token'] as String? : null;
    } catch (_) {}
    if (t == null || t.isEmpty) throw ApiException('MFA_FAILED', v.statusCode);
    return t;
  }

  /// هل الرد معناه «محتاج تحقق بخطوتين» مش «الجلسة بايظة»؟
  /// بنقرا الكود من أى مكان بيرجّعه السيرفر (error/code/error_code/message).
  static bool _needsMfa(dynamic j) {
    if (j is! Map) return false;
    for (final k in const ['error', 'code', 'error_code', 'message']) {
      final v = j[k];
      if (v is String && v.toUpperCase().contains('MFA')) return true;
    }
    return false;
  }

  Future<void> _expire() async {
    await logout();
    onSessionExpired?.call();
  }

  Future<void>? _refreshing;

  /// One refresh at a time: parallel requests share it, so a rotated refresh
  /// token is never used twice (which would end the session).
  Future<void> _doRefresh() => _refreshing ??= _refreshOnce().whenComplete(() => _refreshing = null);

  /// تجديد الجلسة بميزانية: النداء مايستناش التجديد أكتر من `refreshBudget`.
  /// مش بنرمي على المهلة ولا بنقفل الجلسة — التجديد بيكمّل في الخلفية، ولو
  /// التوكن خلص فعلاً أول 401 بيدخل المسار العادي.
  /// بترجع true لو التجديد خلص (نجح أو اترفض)، وfalse لو لسه معلّق بعد الميزانية.
  /// الفرق مهم عند نقطة الاستخدام: «لسه معلّق» مهلة، مش رفض — فممنوع يطرد الجلسة برة.
  Future<bool> _refreshWithinBudget() async {
    try {
      await _doRefresh().timeout(refreshBudget);
      return true;
    } on TimeoutException {
      // التجديد لسه ماشي في الخلفية: النداء بيمشي بالتوكن الحالي.
      return false;
    }
  }

  // ---- shared session storage between tabs ---------------------------------

  static const _mirrorKey = 'sahaba.rt';
  static const _lockKey = 'sahaba.rt.lock';
  static const _lockStale = Duration(seconds: 20);
  static const _refreshTries = 3;

  /// مهلة تحديث الجلسة: قبل كده الـPOST كان من غير مهلة، فلو الاتصال اتعلّق
  /// النداء كان بيفضل مستني قبل ما أي تايم أوت تاني (٢٠ ثانية للطلبات) يشتغل.
  /// قابلة للتغيير في الاختبارات.
  static Duration refreshTimeout = const Duration(seconds: 15);

  /// أقصى وقت يستناه **النداء** للتجديد قبل ما يمشي بالتوكن الحالي.
  /// `refreshTimeout` بتحمي المحاولة الواحدة، بس التجديد بيعيد ٣ مرات
  /// (٣ × ١٥ ثانية + انتظار بينهم) — والنداء بيدخل حلقة مهلته بعد التجديد،
  /// فقايمة زي /admin/bundle كانت تفضل تدور دقيقة كاملة لو GoTrue سكت.
  /// الميزانية دي سقف للتجديد ككل: بعده النداء يبعت بالتوكن الحالي، ولو رد
  /// 401 المسار العادي بياخد دوره. قابلة للتغيير في الاختبارات.
  static Duration refreshBudget = const Duration(seconds: 20);

  /// Reads a key straight out of shared browser storage, past this tab's prefs
  /// cache. Set in main() on the web; null elsewhere.
  static String? Function(String key)? crossTabRead;
  static Future<void> Function(String key, String? value)? crossTabWrite;

  String? _lockId;

  /// Picks up a token another tab already rotated in. Returns true when the
  /// token in memory changed, so the caller knows a retry is worth making.
  bool _adoptNewerToken(SharedPreferences p) {
    final seen = _refresh;
    final stored = crossTabRead?.call(_mirrorKey) ?? p.getString('rt');
    if (stored == null || stored.isEmpty || stored == seen) return false;
    _refresh = stored;
    return true;
  }

  /// True only when the auth server says the refresh token itself is finished.
  /// A bare 400, a 401, a rate limit or a 5xx must never end the session: those
  /// are what logged admins out of a perfectly good session.
  static bool _tokenGone(String body) {
    final b = body.toLowerCase();
    return b.contains('invalid_grant') ||
        b.contains('refresh_token_not_found') ||
        b.contains('refresh token not found');
  }

  /// One refresh channel for the whole browser: a tab only refreshes while it
  /// holds the lock, so two tabs never burn the same rotating token.
  Future<bool> _takeRefreshLock() async {
    final read = crossTabRead;
    final write = crossTabWrite;
    if (read == null || write == null) return true;
    final now = DateTime.now().millisecondsSinceEpoch;
    final held = read(_lockKey);
    if (held != null) {
      final at = int.tryParse(held.split(':').first) ?? 0;
      if (now - at < _lockStale.inMilliseconds) return false;
    }
    final me = '$now:${DateTime.now().microsecondsSinceEpoch}';
    _lockId = me;
    await write(_lockKey, me);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return read(_lockKey) == me;
  }

  Future<void> _releaseRefreshLock() async {
    final read = crossTabRead;
    final write = crossTabWrite;
    final me = _lockId;
    _lockId = null;
    if (read == null || write == null || me == null) return;
    if (read(_lockKey) == me) await write(_lockKey, null);
  }

  /// Renews the access token. The session only ends when the server says the
  /// refresh token is gone for good; a 429, a 5xx, a dropped socket or a token
  /// another tab already replaced all keep it and try again.
  Future<void> _refreshOnce() async {
    final p = await SharedPreferences.getInstance();
    _adoptNewerToken(p);
    for (var attempt = 0; attempt < _refreshTries; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
        _adoptNewerToken(p);
      }
      if (_refresh == null) break;
      if (!await _takeRefreshLock()) {
        // Another tab is refreshing right now. Wait for its result and use the
        // token it rotates in instead of refreshing over it.
        await Future<void>.delayed(const Duration(milliseconds: 350));
        _adoptNewerToken(p);
        continue;
      }
      try {
        http.Response r;
        try {
          r = await http
              .post(
                Uri.parse('$supaUrl/auth/v1/token?grant_type=refresh_token'),
                headers: {'apikey': anonKey, 'content-type': 'application/json'},
                body: jsonEncode({'refresh_token': _refresh}),
              )
              .timeout(refreshTimeout);
        } catch (_) {
          continue; // network hiccup: keep the session and try again
        }
        if (r.statusCode == 200) {
          _apply(jsonDecode(r.body) as Map<String, dynamic>);
          await _save();
          return;
        }
        if (r.statusCode == 429 || r.statusCode >= 500) continue; // transient
        if (!_tokenGone(r.body)) {
          // An unnamed 400/401 is often just the other tab rotating the same
          // token; a newer one on disk makes that a retry, not a sign-out.
          if (_adoptNewerToken(p)) continue;
        }
        await _expire();
        throw ApiException('UNAUTHENTICATED', 401);
      } finally {
        await _releaseRefreshLock();
      }
    }
    if (_refresh == null) {
      await _expire();
      throw ApiException('UNAUTHENTICATED', 401);
    }
    // Nothing said the token was gone, so the session stays; the next call tries again.
    throw ApiException('network', 0);
  }

  Future<void> logout() async {
    _cache.clear();
    _token = null;
    _refresh = null;
    await _save();
  }

  // ---- second factor (TOTP) -------------------------------------------------

  Map<String, String> get _authHeaders => {
        'apikey': anonKey,
        'authorization': 'Bearer ${_token ?? ''}',
        'content-type': 'application/json',
      };

  /// How far this session got: `aal1` right after the password, `aal2` only
  /// once the second factor is answered. Read out of the JWT the auth server
  /// issued; the server is what enforces it, this only picks the screen.
  String? get assuranceLevel {
    final t = _token;
    if (t == null) return null;
    try {
      final parts = t.split('.');
      if (parts.length < 2) return null;
      final b64 = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      final padded = b64 + '=' * ((4 - b64.length % 4) % 4);
      final j = jsonDecode(utf8.decode(base64.decode(padded)));
      return j is Map ? j['aal'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  /// GET /auth/v1/user مع محاولة تانية واحدة بعد ٤٠٠ مللى.
  ///
  /// null معناها إن السيرفر رد فعلًا وقال مفيش جلسة (401/403) — يعنى «مفيش factor».
  /// فشل الشبكة (استثناء أو 5xx) بعد المحاولتين بيرمى ApiException('network')
  /// ومش بيلمس الجلسة: الأدمن مايتطردش عشان الشبكة قطعت.
  Future<Map<String, dynamic>?> _userJson() async {
    for (var attempt = 0;; attempt++) {
      http.Response r;
      try {
        r = await http.get(Uri.parse('$supaUrl/auth/v1/user'), headers: _authHeaders);
      } catch (_) {
        if (attempt >= 1) throw ApiException('network', 0);
        await Future.delayed(const Duration(milliseconds: 400));
        continue;
      }
      if (r.statusCode == 200) {
        try {
          final j = jsonDecode(r.body);
          return j is Map<String, dynamic> ? j : null;
        } catch (_) {
          return null;
        }
      }
      if (r.statusCode == 401 || r.statusCode == 403) return null;
      if (attempt >= 1) throw ApiException('network', r.statusCode);
      await Future.delayed(const Duration(milliseconds: 400));
    }
  }

  /// The verified factor this account has, or null. Asked right after the
  /// password so the app knows whether to show the code screen.
  Future<String?> pendingMfaFactor() async {
    if (_token == null || assuranceLevel == 'aal2') return null;
    final j = await _userJson();
    if (j == null) return null;
    final fs = j['factors'];
    if (fs is! List) return null;
    for (final f in fs) {
      if (f is Map && f['status'] == 'verified' && f['id'] is String) {
        return f['id'] as String;
      }
    }
    return null;
  }

  /// The verified factor on this account, whatever level the session is at.
  /// The setup screen uses it to show "already on" instead of starting a
  /// second enrolment the auth server would refuse.
  Future<({String id, String? name})?> verifiedFactor() async {
    if (_token == null) return null;
    final j = await _userJson();
    if (j == null) return null;
    final fs = j['factors'];
    if (fs is! List) return null;
    for (final f in fs) {
      if (f is Map && f['status'] == 'verified' && f['id'] is String) {
        final n = f['friendly_name'];
        return (id: f['id'] as String, name: n is String ? n : null);
      }
    }
    return null;
  }

  /// Answers the second-factor challenge with the 6 digits. On success the
  /// session becomes aal2 and the fresh tokens replace the aal1 ones.
  Future<void> mfaVerify(String factorId, String code) async {
    http.Response ch;
    try {
      ch = await http.post(
        Uri.parse('$supaUrl/auth/v1/factors/$factorId/challenge'),
        headers: _authHeaders,
        body: '{}',
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (ch.statusCode != 200) throw ApiException('MFA_FAILED', ch.statusCode);
    String? cid;
    try {
      final j = jsonDecode(ch.body);
      cid = j is Map ? j['id'] as String? : null;
    } catch (_) {}
    if (cid == null) throw ApiException('MFA_FAILED', ch.statusCode);
    http.Response v;
    try {
      v = await http.post(
        Uri.parse('$supaUrl/auth/v1/factors/$factorId/verify'),
        headers: _authHeaders,
        body: jsonEncode({'challenge_id': cid, 'code': code.trim()}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (v.statusCode == 422 || v.statusCode == 403 || v.statusCode == 400) {
      throw ApiException('MFA_CODE_WRONG', v.statusCode);
    }
    if (v.statusCode != 200) throw ApiException('MFA_FAILED', v.statusCode);
    _apply(jsonDecode(v.body) as Map<String, dynamic>);
    await _save();
  }

  /// Starts TOTP enrolment. The server answers with the shared secret and an
  /// otpauth:// URI; the secret is only shown once, on the enrolment screen.
  Future<({String id, String secret, String uri})> enrollTotp() async {
    http.Response r;
    try {
      r = await http.post(
        Uri.parse('$supaUrl/auth/v1/factors'),
        headers: _authHeaders,
        body: jsonEncode({'factor_type': 'totp', 'friendly_name': kCloudDashboardTitle}),
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw ApiException('MFA_FAILED', r.statusCode);
    }
    final j = jsonDecode(r.body);
    final id = j is Map ? j['id'] as String? : null;
    final totp = j is Map ? j['totp'] : null;
    final secret = totp is Map ? totp['secret'] as String? : null;
    final uri = totp is Map ? totp['uri'] as String? : null;
    if (id == null || secret == null || uri == null) {
      throw ApiException('MFA_FAILED', r.statusCode);
    }
    return (id: id, secret: secret, uri: uri);
  }

  /// Removes a factor so the account goes back to password only.
  Future<void> unenrollFactor(String factorId) async {
    http.Response r;
    try {
      r = await http.delete(
        Uri.parse('$supaUrl/auth/v1/factors/$factorId'),
        headers: _authHeaders,
      );
    } catch (_) {
      throw ApiException('network', 0);
    }
    if (r.statusCode != 200 && r.statusCode != 204) {
      throw ApiException('MFA_FAILED', r.statusCode);
    }
  }

  // GET cache: identical reads share one request and reuse the answer briefly.
  // Reference data (places, plans) lives longer; any write clears everything.
  final Map<String, ({DateTime at, Future<dynamic> f})> _cache = {};
  static const _stable = {'governorates', 'areas', 'plans', 'store-types', 'food-categories', 'restaurant-food-categories'};

  void clearCache() => _cache.clear();

  Future<dynamic> _req(String method, String path,
      {Map<String, String>? query, Object? body, Duration? timeout, int? attempts}) {
    if (method != 'GET') {
      _cache.clear();
      return _reqRaw(method, path, query: query, body: body, timeout: timeout, attempts: attempts);
    }
    if (path == 'orders' || path.startsWith('orders')) {
      return _reqRaw(method, path, query: query, timeout: timeout, attempts: attempts);
    }
    final key = '$path?${query ?? ''}';
    final hit = _cache[key];
    final ttl = _stable.contains(path) ? const Duration(minutes: 10) : const Duration(seconds: 12);
    if (hit != null && DateTime.now().difference(hit.at) < ttl) return hit.f;
    final f = _reqRaw(method, path, query: query, timeout: timeout, attempts: attempts);
    _cache[key] = (at: DateTime.now(), f: f);
    f.catchError((_) {
      if (_cache[key]?.f == f) _cache.remove(key);
      return null;
    });
    return f;
  }

  Future<dynamic> _reqRaw(String method, String path,
      {Map<String, String>? query, Object? body, Duration? timeout, int? attempts}) async {
    if (_refresh == null) throw ApiException('UNAUTHENTICATED', 401);
    if (_token == null || DateTime.now().isAfter(_exp)) await _refreshWithinBudget();
    // تثبيت منطقة الدالة على منطقة قاعدة البيانات (eu-west-1): من غير كده سوبابيز بتشغّل الدالة عند
    // أقرب نقطة للمستخدم، فكل مستخدم بيدفع مسافة مختلفة على كل استعلام. (query parameter مش هيدر
    // لأن الهيدر المخصص بيحتاج preflight على الويب.)
    final uri = Uri.parse('$apiBase/admin/$path').replace(queryParameters: {
      ...?query,
      'forceFunctionRegion': 'eu-west-1',
    });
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

    // GETs retry on their own: a cold function start, a gateway 5xx, a
    // request timeout or a dead keep-alive socket all look the same to the
    // caller ("مفيش اتصال بالسيرفر") while a retry almost always succeeds.
    // Writes stay single-attempt so nothing ever runs twice.
    //
    // المهلة 45 ثانية مش 20: أول طلب بعد نشر الدالة ممكن ياخد 20 ثانية على السحابة،
    // ولما العميل يستسلم عند 20 بالظبط الصفحة تفضل لاففة على الفاضي وهو شغال.
    // محاولتين بس عشان الحالة السيئة تفضل محدودة (45 + 45).
    // المسار الحرج (شاشة بتقف قدام المستخدم) بيبعت مهلته القصيرة من عنده:
    // timeout + attempts. الافتراضى لسه 45 ثانية × 2 عشان البدء البارد.
    final tries = attempts ?? (method == 'GET' ? NetworkLimits.getAttempts : 1);
    final getTimeout = timeout ?? NetworkLimits.get;
    http.Response? r;
    var timedOut = false;
    // التجديد كان لسه معلّق بعد الميزانية ورد السيرفر 401 برضه: مهلة، مش رفض للجلسة.
    var refreshPending = false;
    for (var a = 0; a < tries; a++) {
      if (a > 0) await Future<void>.delayed(Duration(milliseconds: 400 * a));
      try {
        // السقف هنا مش في الشاشة: كل نداء شبكة في التطبيق بيعدي من المكان ده،
        // فالنداء اللي مالوش مكان يستنى دوره بدل ما يعلّق الـfunction في السيرفر.
        await gate.acquire();
        http.Response resp;
        try {
          resp = await send().timeout(getTimeout);
          if (resp.statusCode == 401) {
            final refreshed = await _refreshWithinBudget();
            resp = await send().timeout(getTimeout);
            if (resp.statusCode == 401 && !refreshed) refreshPending = true;
          }
        } finally {
          gate.release();
        }
        if (resp.statusCode >= 500 && a + 1 < tries) continue;
        r = resp;
        break;
      } catch (e) {
        if (e is TimeoutException) timedOut = true;
        if (e is ApiException && e.code != 'network') rethrow;
      }
    }
    // «مفيش اتصال» و«السيرفر ماردّش» مشكلة واحدة: التانية ليها رقم المهلة عشان
    // الرسالة تقول السبب الحقيقى بدل انتظار صامت.
    if (r == null) {
      if (timedOut) {
        throw ApiException('timeout', 0, waitSeconds: getTimeout.inSeconds);
      }
      throw ApiException('network', 0);
    }
    dynamic j;
    try {
      j = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      j = null;
    }
    if (r.statusCode == 401) {
      // سيرفر الأدمن بيرد 401 MFA_REQUIRED لما الحساب مفعّل عليه التحقق بخطوتين
      // والجلسة لسه aal1، أو لما الحساب مفيهوش عامل مفعّل أصلاً. دى مش جلسة
      // ميتة: ممنوع sign-out، واللى مطلوب خطوة تحقق تانية بس.
      if (_needsMfa(j)) {
        onMfaRequired?.call();
        throw ApiException('MFA_REQUIRED', 401);
      }
      // التجديد لسه معلّق بعد الميزانية: مهلة مش رفض، فممنوع sign-out. النداء بيرجع
      // «السيرفر ماردّش» والجلسة بتفضل، وأول ما التجديد يوصل النداء اللي بعده بيعدي.
      if (refreshPending) throw ApiException('timeout', 0, waitSeconds: getTimeout.inSeconds);
      // The token was rejected even after a refresh: the session is dead, so go back to the login screen.
      await _expire();
      throw ApiException('UNAUTHENTICATED', 401);
    }
    if (r.statusCode >= 400) {
      final c = (j is Map ? j['error'] : null)?.toString() ?? 'HTTP_${r.statusCode}';
      // السيرفر بيبعت الرسالة العربية الجاهزة في message (وبعض المسارات في hint) —
      // بنمرّرها زي ما هي بدل ما اللوحة تترجم الكود من جديد وتضيّع الصياغة الأصلية.
      final hint = j is Map ? (j['message'] ?? j['hint'])?.toString() : null;
      throw ApiException(c, r.statusCode, hint: hint);
    }
    return j;
  }

  Future<List<Map<String, dynamic>>> list(String res,
      {Map<String, String>? query, Duration? timeout, int? attempts}) async {
    final j = await _req('GET', res,
        query: query,
        timeout: timeout ?? NetworkLimits.list,
        attempts: attempts ?? NetworkLimits.listAttempts);
    final k = res == 'orders'
        ? 'orders'
        : res == 'payments'
            ? 'payments'
            : res == 'audit-logs'
                ? 'logs'
                : 'items';
    return ((j as Map)[k] as List).cast<Map<String, dynamic>>();
  }

  Future<dynamic> get(String path, {Map<String, String>? query, Duration? timeout, int? attempts}) =>
      _req('GET', path, query: query, timeout: timeout, attempts: attempts);

  /// POST لمسار بيرجع شكل مخصص (مش item)، زى مسارات قسم الإعلانات.
  Future<dynamic> post(String path, Map<String, dynamic> body) => _req('POST', path, body: body);
  /// POST لصف جديد. رد إنشاء المتجر بيجيب معاه أكواد المتجر الجديد فى `codes`،
  /// ودي بتظهر مرة واحدة بس (السيرفر بيحفظ hash)، فبناخدها هنا ونبعتہا لـonCodes.
  Future<Map<String, dynamic>> create(String res, Map<String, dynamic> body,
      {void Function(Map<String, dynamic> codes)? onCodes}) async {
    final j = await _req('POST', res, body: body) as Map;
    final codes = j['codes'];
    if (onCodes != null && codes is Map) onCodes(Map<String, dynamic>.from(codes));
    return j['item'] as Map<String, dynamic>;
  }
  Future<Map<String, dynamic>> update(String res, String id, Map<String, dynamic> body) async =>
      ((await _req('PATCH', '$res/$id', body: body)) as Map)['item'] as Map<String, dynamic>;
  Future<void> remove(String res, String id) => _req('DELETE', '$res/$id');
  Future<List<Map<String, dynamic>>> restaurantCategoryLinks(String restaurantId) async {
    final j = await _req('GET', 'restaurant-food-categories', query: {'restaurant_id': restaurantId}) as Map;
    return (j['links'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> linkCategory(String restaurantId, String categoryId) =>
      _req('POST', 'restaurant-food-categories', body: {'restaurant_id': restaurantId, 'category_id': categoryId});

  Future<void> unlinkCategory(String restaurantId, String categoryId) =>
      _req('DELETE', 'restaurant-food-categories', body: {'restaurant_id': restaurantId, 'category_id': categoryId});
  Future<void> setOrderStatus(String id, String status, {String? reason}) =>
      _req('PATCH', 'orders/$id/status',
          body: {'status': status, if (reason != null && reason.isNotEmpty) 'reason': reason});
  Future<String> rotateCode(String restaurantId) async {
    final j = await _req('POST', 'restaurants/$restaurantId/rotate-code');
    return (j as Map)['code'] as String;
  }

  /// كود تفعيل تطبيق الاستقبال — منفصل تماماً عن كود المتجر.
  /// إصدار أكواد لمتجر موجود (صف 819b): بيرجّع merchant_code و reception_code
  /// نص مرة واحدة، و409 CODE_ALREADY_SET لو المتجر عنده كود بالفعل (مفيش تدوير).
  Future<Map<String, dynamic>> issueStoreCodes(String restaurantId) async {
    final j = await post('restaurants/$restaurantId/issue-codes', const {});
    return Map<String, dynamic>.from(j as Map);
  }

  Future<String> rotateReceptionCode(String restaurantId) async {
    final j = await _req('POST', 'restaurants/$restaurantId/reception-code');
    return (j as Map)['code'] as String;
  }

  /// كود لوحة التاجر — منفصل عن كود التطبيق وعن كود الاستقبال.
  ///
  /// النداء بيروح على دالة `merchant` (مش دالة الأدمن) لأن الكود بيتولد ويتخزن
  /// هناك؛ الصلاحية بتتأكد بنفس توكن الأدمن، وبترجع الكود مرة واحدة بس.
  Future<String> rotateMerchantCode(String restaurantId) async {
    if (_refresh == null) throw ApiException('UNAUTHENTICATED', 401);
    if (_token == null || DateTime.now().isAfter(_exp)) await _refreshWithinBudget();
    final uri = Uri.parse('$merchantBase/admin/rotate-code')
        .replace(queryParameters: {'forceFunctionRegion': 'eu-west-1'});
    Future<http.Response> send() => http
        .post(uri,
            headers: {
              'authorization': 'Bearer $_token',
              'apikey': anonKey,
              'content-type': 'application/json',
            },
            body: jsonEncode({'restaurant_id': restaurantId}))
        .timeout(const Duration(seconds: 45));
    var r = await send();
    if (r.statusCode == 401) {
      await _refreshWithinBudget();
      r = await send();
    }
    dynamic j;
    try {
      j = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      j = null;
    }
    if (r.statusCode >= 400) {
      final c = (j is Map ? j['error'] : null)?.toString() ?? 'HTTP_${r.statusCode}';
      throw ApiException(c, r.statusCode);
    }
    final code = j is Map ? j['code']?.toString() : null;
    if (code == null || code.isEmpty) throw ApiException('BAD_RESPONSE', r.statusCode);
    return code;
  }

  Future<List<Map<String, dynamic>>> getHours(String rid) async =>
      (((await _req('GET', 'restaurants/$rid/hours')) as Map)['hours'] as List).cast<Map<String, dynamic>>();
  Future<void> putHours(String rid, List<Map<String, dynamic>> hours) =>
      _req('PUT', 'restaurants/$rid/hours', body: {'hours': hours});


  /// PATCH a resource whose answer is not the generic {item: ...} envelope
  /// (admin/couriers/:id answers {courier: ...}); update() would cast null and throw.
  Future<dynamic> patch(String path, Map<String, dynamic> body) => _req('PATCH', path, body: body);
  Future<dynamic> put(String path, Map<String, dynamic> body) => _req('PUT', path, body: body);

  Future<dynamic> delete(String path) => _req('DELETE', path);
  Future<dynamic> del(String path, Map<String, dynamic> body) => _req('DELETE', path, body: body);

  /// Uploads image bytes to the menu-media bucket and returns the public URL.
  /// Uploads a category image (no restaurant): compressed client-side by the caller.
  Future<String> uploadCategoryImage(String ext, List<int> bytes) =>
      uploadPublicImage('food-categories', ext, bytes);

  /// صورة عامة مش مربوطة بمتجر (التصنيفات، أنواع المتاجر).
  Future<String> uploadPublicImage(String kind, String ext, List<int> bytes) async {
    final j = await _req('POST', 'uploads', body: {'kind': kind, 'ext': ext}) as Map;
    final r = await http.put(Uri.parse(j['upload_url'] as String),
        headers: {'content-type': j['content_type'] as String, 'x-upsert': 'true'}, body: bytes);
    if (r.statusCode >= 300) throw ApiException('UPLOAD_FAILED', r.statusCode);
    return j['public_url'] as String;
  }

  Future<String> uploadImage(String restaurantId, String kind, String ext, List<int> bytes) async {
    final j = await _req('POST', 'uploads', body: {'restaurant_id': restaurantId, 'kind': kind, 'ext': ext}) as Map;
    final r = await http.put(Uri.parse(j['upload_url'] as String),
        headers: {'content-type': j['content_type'] as String, 'x-upsert': 'true'}, body: bytes);
    if (r.statusCode >= 300) throw ApiException('UPLOAD_FAILED', r.statusCode);
    return j['public_url'] as String;
  }
}
