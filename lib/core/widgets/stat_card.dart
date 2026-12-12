import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import 'info_tip.dart';

/// بطاقة رقم إحصائي (قيمة كبيرة + عنوان صغير + أيقونة). مشتركة بين الرئيسية
/// والتقارير المالية — أى شاشة فيها ملخص أرقام تستخدمها بدل ما تخترع كارت جديد.
///
/// البطاقة مالهاش عرض ثابت: بتاخد العرض اللى بيديهولها الأب، والأب بيحطها فى
/// [ResponsiveGrid] فعدد الأعمدة بيتغيّر مع مقاس الشاشة.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final String? tip;

  /// سطر صغير تحت الرقم بيقول الرقم ده عن إيه بالظبط (مثلاً: بدون متاجر
  /// التجربة). اختيارى — أى كارت مش بيمرره شكله ما بيتغيّرش.
  final String? note;
  const StatCard({super.key, required this.label, required this.value, required this.icon, this.color, this.onTap, this.tip, this.note});

  @override
  Widget build(BuildContext context) {
    return Card(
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
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value, maxLines: 1, style: AppText.cardTitle.copyWith(fontSize: AppText.size2xl)),
                ),
                Row(children: [
                  Flexible(
                    child: Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: kInkMuted, fontSize: AppText.sizeSm)),
                  ),
                  if (tip != null && tip!.isNotEmpty) infoTip(tip!),
                ]),
                if (note != null && note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(note!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: kInkMuted)),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
