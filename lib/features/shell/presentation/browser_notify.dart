// ignore: deprecated_member_use
import 'dart:html' as html;

/// تنبيه المتصفح (Notification API) — من غير FCM ولا باك-إند.
/// لو المتصفح مش داعم أو الإذن مرفوض، بترجع false وبنكتفى بالتنبيه جوه اللوحة
/// (اللى لازم يشتغل دايماً).
bool notifyBrowser(String title, String body) {
  try {
    if (!html.Notification.supported) return false;
    if (html.Notification.permission != 'granted') {
      // أول مرة بس: بنطلب الإذن ونكتفى بالتنبيه الداخلى لحد ما الأدمن يسمح.
      html.Notification.requestPermission();
      return false;
    }
    html.Notification("$title — $body");
    return true;
  } catch (_) {
    return false;
  }
}
