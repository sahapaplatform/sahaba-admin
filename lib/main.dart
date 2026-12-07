// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:material_ui/material_ui.dart';
import 'app/app.dart';
import 'core/config/config.dart';
import 'core/network/api.dart';
import 'core/constants/app_strings.dart';

/// Chat apps fetch every shared link to build a preview, and Supabase's verify
/// endpoint burns the recovery token on the first fetch — so the person who
/// taps afterwards lands on a dead link. A link shared over chat therefore
/// points here with `#t=<token>`. The token rides in the fragment, which the
/// browser never sends to a server and proxies never log, and only a real page
/// load, which runs this code, trades it in.
bool _handOffRecoveryToken() {
  final t = Uri.splitQueryString(Uri.base.fragment)['t'] ?? '';
  if (t.isEmpty) return false;
  final verify = '$supaUrl/auth/v1/verify?token=${Uri.encodeComponent(t)}'
      '&type=recovery&redirect_to=${Uri.encodeComponent('https://sahaba-admin-app.web.app/')}';
  // Strip the token from the address bar and from this history entry before
  // leaving, so it is not left behind in a back-button entry.
  // ignore: deprecated_member_use
  html.window.history.replaceState(null, '', '/');
  // ignore: deprecated_member_use
  html.window.location.replace(verify);
  return true;
}

/// Reads the password-recovery session Supabase puts in the URL fragment
/// after the emailed link is clicked, and strips it from the address bar.
Map<String, String>? _recoveryFromUrl() {
  try {
    final frag = Uri.base.fragment;
    if (frag.isEmpty) return null;
    final q = Uri.splitQueryString(frag);
    if (q['type'] == 'recovery' && (q['access_token'] ?? '').isNotEmpty) {
      // ignore: deprecated_member_use
      html.window.history.replaceState(null, '', '/');
      return q;
    }
  } catch (_) {}
  return null;
}

/// A used or expired link comes back with `error_description` in the fragment
/// instead of a session. Show that as a plain message on the login screen, so a
/// dead link never looks like "the app just opened the login page".
String? _linkErrorFromUrl() {
  try {
    final frag = Uri.base.fragment;
    if (frag.isEmpty) return null;
    final q = Uri.splitQueryString(frag);
    if ((q['error_code'] ?? '').isNotEmpty || (q['error_description'] ?? '').isNotEmpty) {
      // ignore: deprecated_member_use
      html.window.history.replaceState(null, '', '/');
      return kExpiredLinkHint;
    }
  } catch (_) {}
  return null;
}

/// A link pasted into a tab where the app is already open changes only the
/// fragment, and a fragment-only change does not reload the page — so the
/// startup code above would never see the token. Reload on such a change and
/// let the normal startup path handle it.
void _reloadOnIncomingRecoveryFragment() {
  // ignore: deprecated_member_use
  html.window.onHashChange.listen((_) {
    final q = Uri.splitQueryString(Uri.base.fragment);
    final isToken = (q['t'] ?? '').isNotEmpty;
    final isSession = q['type'] == 'recovery' && (q['access_token'] ?? '').isNotEmpty;
    if (!isToken && !isSession) return;
    // ignore: deprecated_member_use
    html.window.location.reload();
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The refresh token is mirrored into localStorage so a second tab sees the
  // token the first one rotated in, and the refresh lock is shared the same
  // way. Without this a reload in one tab can end the session in the other.
  // ignore: deprecated_member_use
  Api.crossTabRead = (key) => html.window.localStorage[key];
  Api.crossTabWrite = (key, value) async {
    // ignore: deprecated_member_use
    if (value == null) {
      // ignore: deprecated_member_use
      html.window.localStorage.remove(key);
    } else {
      // ignore: deprecated_member_use
      html.window.localStorage[key] = value;
    }
  };
  if (_handOffRecoveryToken()) return;
  _reloadOnIncomingRecoveryFragment();
  final recovery = _recoveryFromUrl();
  final linkNotice = recovery == null ? _linkErrorFromUrl() : null;
  await Api.i.restore();
  runApp(AdminApp(recovery: recovery, linkNotice: linkNotice));
}

