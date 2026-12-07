import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_colors.dart';

/// عدّاد صغير جنب بند فى القايمة الجانبية. صفر = مفيش حاجة تتعرض.
class NavBadge extends StatelessWidget {
  final int count;
  const NavBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: kDanger,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: kWhite,
          fontSize: AppText.sizeXxs,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      ),
    );
  }
}
