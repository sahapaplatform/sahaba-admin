/// كل تعامل مع المتصفح من مكان واحد: العنوان وتاريخ الرجوع، التخزين المحلى
/// (local/session storage)، وتنبيهات المتصفح.
///
/// الواجهة هنا مالهاش أى نوع من `dart:html`، فالشاشات والـcubits بتنادي عليها
/// عادى والاختبارات بتشتغل على الـVM. التنفيذ الحقيقى فى `browser_web.dart`
/// (بيتشاف على الويب بس)، والنسخة الفاضية فى `browser_vm.dart` للاختبارات.
library;

import 'browser_vm.dart' if (dart.library.js_interop) 'browser_web.dart' as impl;

class Browser {
  const Browser._();

  /// يغيّر العنوان من غير ما يضيف خطوة جديدة فى تاريخ الرجوع.
  static void replacePath(String path) => impl.replacePath(path);

  /// يغيّر العنوان ويضيف خطوة، فزرار الرجوع بيفضل شغال.
  static void pushPath(String path) => impl.pushPath(path);

  /// يفتح عنوان خارجى مكان الصفحة الحالية، من غير خطوة رجوع للصفحة اللى فيها التوكن.
  static void replaceLocation(String url) => impl.replaceLocation(url);

  static void reload() => impl.reload();

  /// رجوع/تقدّم المتصفح. بيرجع دالة بتوقف السماع.
  static void Function() onPopState(void Function() handler) => impl.onPopState(handler);

  /// تغيير الجزء اللى بعد `#` فى العنوان (رابط اتلصق فى تاب مفتوح). بيرجع دالة بتوقف السماع.
  static void Function() onHashChange(void Function() handler) => impl.onHashChange(handler);

  static String? readLocal(String key) => impl.readLocal(key);

  static void writeLocal(String key, String value) => impl.writeLocal(key, value);

  static void removeLocal(String key) => impl.removeLocal(key);

  static String? readSession(String key) => impl.readSession(key);

  static void writeSession(String key, String value) => impl.writeSession(key, value);

  /// تنبيه المتصفح (Notification API) — من غير FCM ولا باك-إند.
  /// بيرجع false لو المتصفح مش داعم أو الإذن مرفوض، وساعتها بنكتفى بالتنبيه
  /// جوه اللوحة (اللى لازم يشتغل دايماً).
  static bool notify(String title, String body) => impl.notify(title, body);
}
