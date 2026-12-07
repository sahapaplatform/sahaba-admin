import 'package:material_ui/material_ui.dart';
import 'layout.dart';
import '../theme/app_spacing.dart';
import '../theme/app_colors.dart';

/// ListTile that moves its action buttons under the text on narrow screens.
class ResTile extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final List<Widget> actions;
  final bool dense;
  final EdgeInsetsGeometry? contentPadding;
  final VoidCallback? onTap;
  const ResTile(
      {super.key,
      this.leading,
      required this.title,
      this.subtitle,
      this.actions = const [],
      this.dense = false,
      this.contentPadding,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    if (!isNarrow(context)) {
      return ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        dense: dense,
        contentPadding: contentPadding,
        onTap: onTap,
        trailing: actions.isEmpty ? null : Row(mainAxisSize: MainAxisSize.min, children: actions),
      );
    }
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: (contentPadding ?? const EdgeInsets.symmetric(horizontal: AppSpacing.md)).resolve(Directionality.of(context)).add(const EdgeInsets.symmetric(vertical: AppSpacing.sm)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.md)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              DefaultTextStyle.merge(style: Theme.of(context).textTheme.titleMedium, child: title),
              if (subtitle != null)
                DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kInkSoft), child: subtitle!),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Wrap(spacing: 2, runSpacing: 0, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
