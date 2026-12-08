import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

/// آخر صف في دفتر الإعلانات: عدد الصفوف المعروضة بيتعرض دايمًا،
/// وزرار «حمّل الأقدم» بيظهر بس لما فيه قيود أقدم (وبيختفي لما القائمة تخلص).
class AdsLedgerFooter extends StatelessWidget {
  const AdsLedgerFooter({
    super.key,
    required this.shown,
    required this.hasMore,
    this.loadingMore = false,
    this.moreError = false,
    this.onLoadOlder,
  });

  /// عدد الصفوف المعروضة حاليًا.
  final int shown;
  final bool hasMore;
  final bool loadingMore;
  final bool moreError;
  final VoidCallback? onLoadOlder;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Column(
      children: [
        if (moreError)
          Text(
            kAuditLoadOlderFailed,
            style: const TextStyle(fontSize: 12, color: kInkSoft),
          ),
        Text(
          '$kAuditShownRows$shown',
          style: const TextStyle(fontSize: 11.5, color: kInkMuted),
        ),
        if (hasMore) ...[
          const SizedBox(height: AppSpacing.xs),
          loadingMore
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : OutlinedButton(
                  onPressed: onLoadOlder,
                  child: const Text(kAuditLoadOlder),
                ),
        ],
      ],
    ),
  );
}
