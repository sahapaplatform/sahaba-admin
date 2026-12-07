import 'package:material_ui/material_ui.dart';

bool isNarrow(BuildContext c) => MediaQuery.of(c).size.width < 600;

EdgeInsets pagePad(BuildContext c, {double top = 8}) {
  final h = isNarrow(c) ? 12.0 : 24.0;
  return EdgeInsets.fromLTRB(h, top, h, 24);
}

Widget emptyState(String t) => Center(
    child: Padding(padding: const EdgeInsets.all(40), child: Text(t, style: const TextStyle(color: Colors.grey))));

/// Full-height empty state for a screen body: it still scrolls, so the
/// pull-down refresh keeps working on a screen with nothing on it yet.
Widget emptyPage(String t) => LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bc.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            ),
          ),
        ),
      ),
    );
