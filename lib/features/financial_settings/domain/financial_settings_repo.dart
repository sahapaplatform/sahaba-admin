import '../../../core/network/api.dart';
import 'financial_settings.dart';

/// الداتا اللي شاشة الإعدادات المالية بتحتاجها.
///
/// المصدر واحد: `GET admin/settings` (جدول platform_settings) + `GET admin/governorates`
/// لأسماء المحافظات. القراءة من `settings`، والكتابة `PUT admin/settings` للأرقام
/// اللي ملهاش شاشة تانية بس — كل مفتاح ليه كاتب واحد في اللوحة كلها.
abstract class FinancialSettingsRepo {
  Future<FinancialSettingsSnapshot> load();

  /// حفظ مفتاح واحد أو أكتر (مفاتيح platform_settings المسموح بها في الـAPI).
  Future<void> save(Map<String, String> body);

  void clearCache();
}

class ApiFinancialSettingsRepo implements FinancialSettingsRepo {
  const ApiFinancialSettingsRepo();

  @override
  Future<FinancialSettingsSnapshot> load() async {
    final s = await Api.i.get('settings') as Map;
    final g = await Api.i.get('governorates') as Map;
    final rows = (s['settings'] as List).cast<Map>();
    final vals = {for (final r in rows) '${r['key']}': '${r['value']}'};
    final govs = (g['governorates'] as List).cast<Map<String, dynamic>>();
    return buildFinancialSettings(vals, govs);
  }

  @override
  Future<void> save(Map<String, String> body) async {
    await Api.i.put('settings', body);
  }

  @override
  void clearCache() => Api.i.clearCache();
}
