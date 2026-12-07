import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'info_tip.dart';
import '../theme/app_text.dart';
import '../theme/app_spacing.dart';

/// قسم قابل للطي (عنوان + أيقونة + تلميح تول تب + سهم طي) — لغة التصميم المشتركة للفورمز وشاشات التقارير.
/// اتنقل من فورم الخصومات لما الشاشات التانية احتاجته. children positional.
/// استخدم collapsed=true لو القسم طويل ومش محوري، و step لترقيم الخطوات في الفورمز.
class DSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  final bool collapsed;
  final List<Widget> children;
  const DSection(this.title, this.icon, this.children, {super.key, this.hint, this.step, this.collapsed = false});
  @override
  State<DSection> createState() => _DSectionState();
}

class _DSectionState extends State<DSection> {
  late bool _open = !widget.collapsed;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: _open ? const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm) : const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
      decoration: BoxDecoration(
        color: kFillSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: kBorderSoft),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(children: [
              if (widget.step != null) ...[
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                  child: Text('${widget.step}',
                      style: const TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w800, color: kWhite)),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Icon(widget.icon, size: 20, color: cs.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: AppText.sizeLg, fontWeight: FontWeight.w800),
                ),
              ),
              if (widget.hint != null) infoTip(widget.hint!),
              Icon(_open ? Icons.expand_less : Icons.expand_more, color: kInkMuted),
            ]),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: AppSpacing.md),
          ...widget.children,
        ],
      ]),
    );
  }
}
