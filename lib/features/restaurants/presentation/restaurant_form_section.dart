part of 'restaurant_form.dart';

/// قسم في فورم المتجر. بيبقى قابل للطي: الأقسام المهمة مفتوحة على طول
/// والباقي متطوي بعنوانه بس عشان الفورم مايبقاش طويل وملخبط.
class _Section extends StatefulWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  // true = يبدأ متطوي (العنوان بس يظهر، ويتفتح بضغطة)
  final bool collapsed;
  final List<Widget> children;
  const _Section(
    this.title,
    this.icon,
    this.children, {
    this.hint,
    this.step,
    this.collapsed = false,
  });
  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late bool _open = !widget.collapsed;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: _open
          ? const EdgeInsets.fromLTRB(16, 14, 16, 8)
          : const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: kFillSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  if (widget.step != null) ...[
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${widget.step}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(widget.icon, size: 20, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (widget.hint != null) infoTip(widget.hint!),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
          ),
          if (_open) ...[const SizedBox(height: 14), ...widget.children],
        ],
      ),
    );
  }
}
