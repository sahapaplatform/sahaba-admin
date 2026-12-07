import 'package:material_ui/material_ui.dart';
import '../theme/app_spacing.dart';
import '../theme/app_colors.dart';

bool isNarrow(BuildContext c) => MediaQuery.of(c).size.width < 600;

EdgeInsets pagePad(BuildContext c, {double top = 8}) {
  final h = isNarrow(c) ? 12.0 : 24.0;
  return EdgeInsets.fromLTRB(h, top, h, AppSpacing.xl);
}

Widget emptyState(String t) => Center(
    child: Padding(padding: const EdgeInsets.all(AppSpacing.xxl), child: Text(t, style: const TextStyle(color: kInkMuted))));

/// Full-height empty state for a screen body: it still scrolls, so the
/// pull-down refresh keeps working on a screen with nothing on it yet.
Widget emptyPage(String t) => LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: kInkMuted)),
            ),
          ),
        ),
      ),
    );
