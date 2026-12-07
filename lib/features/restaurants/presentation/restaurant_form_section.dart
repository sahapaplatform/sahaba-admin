part of 'restaurant_form.dart';

/// قسم في فورم المتجر. بيبقى قابل للطي: الأقسام المهمة مفتوحة على طول
/// والباقي متطوي بعنوانه بس عشان الفورم مايبقاش طويل وملخبط.
/// الفتح والطي بقى فى حالة الكوبيت، فمفيش setState هنا.
class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;
  const _Section(this.title, this.icon, this.children,
      {this.hint, this.step, required this.open, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: open ? const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm) : const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
      decoration: BoxDecoration(
        color: kFillSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: kBorderSoft),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(children: [
              if (step != null) ...[
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                  child: Text('$step',
                      style: const TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w800, color: kWhite)),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Icon(icon, size: 20, color: cs.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: const TextStyle(fontSize: AppText.sizeLg, fontWeight: FontWeight.w800))),
              if (hint != null) infoTip(hint!),
              Icon(open ? Icons.expand_less : Icons.expand_more, color: kInkMuted),
            ]),
          ),
        ),
        if (open) ...[
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ]),
    );
  }
}
