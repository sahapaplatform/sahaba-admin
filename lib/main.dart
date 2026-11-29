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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final recovery = _recoveryFromUrl();
  await Api.i.restore();
  runApp(AdminApp(recovery: recovery));
}

