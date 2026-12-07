import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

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
