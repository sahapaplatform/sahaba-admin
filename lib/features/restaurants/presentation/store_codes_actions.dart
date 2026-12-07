import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';

/// أكواد المتجر اللي صاحب المتجر بيحتاجها فعلًا في شاشة المتجر:
/// كود لوحة التاجر (الويب) وكود الاستقبال (تابلت/موبايل المطعم).
///
/// المكان ده كان فيه «كود التطبيق»، واتبدل بكود لوحة التاجر (2026-12-07):
/// مبقاش فيه تطبيق بيستهلك كود التطبيق، وأحمد اختار إن المتجر يبقى بكودين بس.
class StoreCodesActions extends StatelessWidget {
  const StoreCodesActions({
    super.key,
    required this.onMerchantCode,
    required this.onReceptionCode,
  });

  /// بيولّد كود لوحة تاجر جديد ويعرضه مرة واحدة.
  final VoidCallback onMerchantCode;

  /// بيولّد كود استقبال جديد ويعرضه مرة واحدة.
  final VoidCallback onReceptionCode;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, String t, VoidCallback f) => SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: f,
        icon: Icon(i, size: 18),
        label: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: btn(
              Icons.dashboard_customize_outlined,
              kMerchantCode,
              onMerchantCode,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: btn(Icons.vpn_key, kReceptionCode, onReceptionCode)),
        ],
      ),
    );
  }
}
