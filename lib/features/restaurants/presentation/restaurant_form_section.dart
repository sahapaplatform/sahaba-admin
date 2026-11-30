part of 'restaurant_form.dart';

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  final List<Widget> children;
  const _Section(this.title, this.icon, this.children, {this.hint, this.step});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7E1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (step != null) ...[
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
              child: Text('$step',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            const SizedBox(width: 8),
          ],
          Icon(icon, size: 20, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        ]),
        if (hint != null)
          Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(hint!, style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.grey.shade700))),
        const SizedBox(height: 14),
        ...children,
      ]),
    );
  }
}
