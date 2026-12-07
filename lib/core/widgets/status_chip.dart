import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../constants/app_strings.dart';
import '../theme/app_text.dart';
import '../theme/app_spacing.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor[status] ?? kInkMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(statusAr[status] ?? status,
          style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: AppText.sizeXs)),
    );
  }
}
