import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';

/// أكواد المتجر اللي صاحب المتجر بيحتاجها فعلًا في شاشة المتجر:
/// كود لوحة التاجر (الويب) وكود الاستقبال (تابلت/موبايل المطعم).
///
/// «كود التطبيق» اتشال من هنا (2026-12-07): مبقاش فيه تطبيق بيستهلكه، فمبقاش
/// منطقي الزرار يفضل يولّد كود مالوش مستهلك. عمود `order_app_code_hash` والـAPI
/// زي ما هما على السيرفر، عشان أي جهاز قديم لسه شغال بكود تطبيق مايبوظش.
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
            label: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis)));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: btn(Icons.dashboard_customize_outlined, kMerchantCode, onMerchantCode)),
        const SizedBox(width: 10),
        Expanded(child: btn(Icons.vpn_key, kReceptionCode, onReceptionCode)),
      ]),
      const SizedBox(height: 8),
      const Text(kAppCodeRemovedNote,
          style: TextStyle(fontSize: 12, height: 1.5, color: Colors.black54)),
      const SizedBox(height: 10),
    ]);
  }
}
