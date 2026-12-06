// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:material_ui/material_ui.dart';
import 'app/app.dart';
import 'core/network/api.dart';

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
      return 'اللينك ده منتهي أو اتستخدم قبل كده. اطلب لينك جديد من «نسيت كلمة السر؟» تحت.';
    }
  } catch (_) {}
  return null;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final recovery = _recoveryFromUrl();
  final linkNotice = recovery == null ? _linkErrorFromUrl() : null;
  await Api.i.restore();
  runApp(AdminApp(recovery: recovery, linkNotice: linkNotice));
}

