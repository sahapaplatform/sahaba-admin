// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

/// تنفيذ [Browser] على الويب. الملف الوحيد فى التطبيق اللى بيستورد `dart:html`.

void replacePath(String path) {
  try {
    html.window.history.replaceState(null, '', path);
  } catch (_) {}
}

void pushPath(String path) {
  try {
    html.window.history.pushState(null, '', path);
  } catch (_) {}
}

void replaceLocation(String url) => html.window.location.replace(url);

void reload() => html.window.location.reload();

void Function() onPopState(void Function() handler) {
  final sub = html.window.onPopState.listen((_) => handler());
  return sub.cancel;
}

void Function() onHashChange(void Function() handler) {
  final sub = html.window.onHashChange.listen((_) => handler());
  return sub.cancel;
}

String? readLocal(String key) {
  try {
    return html.window.localStorage[key];
  } catch (_) {
    return null;
  }
}

void writeLocal(String key, String value) {
  try {
    html.window.localStorage[key] = value;
  } catch (_) {}
}

void removeLocal(String key) {
  try {
    html.window.localStorage.remove(key);
  } catch (_) {}
}

String? readSession(String key) {
  try {
    return html.window.sessionStorage[key];
  } catch (_) {
    return null;
  }
}

void writeSession(String key, String value) {
  try {
    html.window.sessionStorage[key] = value;
  } catch (_) {}
}

bool notify(String title, String body) {
  try {
    if (!html.Notification.supported) return false;
    if (html.Notification.permission != 'granted') {
      // أول مرة بس: بنطلب الإذن ونكتفى بالتنبيه الداخلى لحد ما الأدمن يسمح.
      html.Notification.requestPermission();
      return false;
    }
    html.Notification('$title — $body');
    return true;
  } catch (_) {
    return false;
  }
}
