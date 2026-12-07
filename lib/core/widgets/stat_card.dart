import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'layout.dart';
import 'info_tip.dart';
import '../theme/app_text.dart';
import '../theme/app_spacing.dart';

/// بطاقة رقم إحصائي (قيمة كبيرة + عنوان صغير + أيقونة). مشتركة بين الرئيسية والتقارير المالية -
/// أي شاشة فيها ملخص أرقام تستخدمها بدل ما تخترع كارت جديد.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final String? tip;
  const StatCard({super.key, required this.label, required this.value, required this.icon, this.color, this.onTap, this.tip});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isNarrow(context) ? (MediaQuery.of(context).size.width - 38) / 2 : 230,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: (color ?? kBrand).withValues(alpha: 0.12),
                child: Icon(icon, color: color ?? kBrand),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, maxLines: 1, style: const TextStyle(fontSize: AppText.size2xl, fontWeight: FontWeight.bold))),
                  Row(children: [
                    Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kInkMuted, fontSize: AppText.sizeSm))),
                    if (tip != null && tip!.isNotEmpty) infoTip(tip!),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
