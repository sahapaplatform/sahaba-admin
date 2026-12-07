import '../../../core/network/api.dart';
import 'financial_settings.dart';

/// الداتا اللي شاشة الإعدادات المالية بتحتاجها.
///
/// المصدر واحد: `GET admin/settings` (جدول platform_settings) + `GET admin/governorates`
/// لأسماء المحافظات. الشاشة قراءة بس، فمفيش أي `put` هنا — وده مقصود:
/// المفتاح الواحد ليه كاتب واحد بس، وكل كاتب في شاشته.
abstract class FinancialSettingsRepo {
  Future<FinancialSettingsSnapshot> load();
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
  void clearCache() => Api.i.clearCache();
}
