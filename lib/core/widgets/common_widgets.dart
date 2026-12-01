import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../constants/app_strings.dart';
import 'feedback.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(statusAr[status] ?? status,
          style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

bool isNarrow(BuildContext c) => MediaQuery.of(c).size.width < 600;

EdgeInsets pagePad(BuildContext c, {double top = 8}) {
  final h = isNarrow(c) ? 12.0 : 24.0;
  return EdgeInsets.fromLTRB(h, top, h, 24);
}

class PageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const PageHeader(this.title, {super.key, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    final n = isNarrow(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(n ? 12 : 24, n ? 12 : 20, n ? 12 : 24, 8),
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
        padding: (contentPadding ?? const EdgeInsets.symmetric(horizontal: 12)).resolve(Directionality.of(context)).add(const EdgeInsets.symmetric(vertical: 6)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              DefaultTextStyle.merge(style: Theme.of(context).textTheme.titleMedium, child: title),
              if (subtitle != null)
                DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54), child: subtitle!),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(spacing: 2, runSpacing: 0, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Loads data with loading / error states and a retry button.
class Loader<T> extends StatelessWidget {
  final Future<T>? future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  const Loader({super.key, required this.future, required this.builder, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errText(s.error!)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
            ]),
          );
        }
        return builder(s.data as T);
      },
    );
  }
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

/// Pull the screen down (a finger on a phone, or a mouse drag on a computer)
/// to reload it. [onRefresh] should clear the GET cache and await the screen's
/// own reload, so the spinner stays until the new data is in.
class PullToRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  const PullToRefresh({super.key, required this.onRefresh, required this.child});
  @override
  Widget build(BuildContext context) => RefreshIndicator(
        color: kBrand,
        backgroundColor: Colors.white,
        onRefresh: onRefresh,
        child: child,
      );
}

/// Restaurant dropdown used by several pages.
class RestaurantPicker extends StatelessWidget {
  final List<Map<String, dynamic>> restaurants;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool allowAll;
  const RestaurantPicker(
      {super.key,
      required this.restaurants,
      required this.value,
      required this.onChanged,
      this.allowAll = true});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: DropdownButtonFormField<String?>(
        initialValue: value,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'المتجر', isDense: true, border: OutlineInputBorder()),
        items: [
          if (allowAll) const DropdownMenuItem<String?>(value: null, child: Text('كل المتاجر')),
          for (final r in restaurants)
            DropdownMenuItem<String?>(value: r['id'] as String, child: Text('${r['name']}')),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
