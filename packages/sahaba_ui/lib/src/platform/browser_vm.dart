/// نسخة الاختبارات (الـVM) من [Browser]: مفيش متصفح، فالتخزين فى الذاكرة
/// والعنوان والتنبيهات من غير أى أثر. نفس الأسماء بالظبط زى نسخة الويب.
final Map<String, String> _local = {};
final Map<String, String> _session = {};

void replacePath(String path) {}

void pushPath(String path) {}

void replaceLocation(String url) {}

void reload() {}

void Function() onPopState(void Function() handler) => () {};

void Function() onHashChange(void Function() handler) => () {};

String? readLocal(String key) => _local[key];

void writeLocal(String key, String value) => _local[key] = value;

void removeLocal(String key) => _local.remove(key);

String? readSession(String key) => _session[key];

void writeSession(String key, String value) => _session[key] = value;

bool notify(String title, String body) => false;
