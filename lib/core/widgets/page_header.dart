import 'package:material_ui/material_ui.dart';
import 'layout.dart';
import '../theme/app_spacing.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const PageHeader(this.title, {super.key, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    final n = isNarrow(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(n ? AppSpacing.md : AppSpacing.xl, n ? AppSpacing.md : AppSpacing.xl, n ? AppSpacing.md : AppSpacing.xl, AppSpacing.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
        ],
      ),
    );
  }
}
