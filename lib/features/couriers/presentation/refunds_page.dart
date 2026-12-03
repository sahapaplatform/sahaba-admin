import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// شاشة "الاستردادات": فلوس الطلبات المدفوعة أونلاين اللي بترجع للعميل أوتوماتيك لما الطلب يتلغي (غير فشل العميل بعد الاستلام).
/// الداتا: GET admin/refunds، POST admin/refunds/:id/retry (للي فشل بس).
class RefundsPage extends StatefulWidget {
  const RefundsPage({super.key});
  @override
  State<RefundsPage> createState() => _RefundsPageState();
}

const _statusAr = {
  'pending': 'مستني',
  'processing': 'بيتنفذ',
  'succeeded': 'اتسترد',
  'failed': 'فشل',
};

class _RefundsPageState extends State<RefundsPage> {
  Future<dynamic>? _f;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.get('refunds'));

  Future<void> _retry(Map<String, dynamic> r) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await Api.i.post('refunds/${r['id']}/retry', {});
      if (mounted) toast(context, 'اتبعت للاسترداد تاني');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _card(Map<String, dynamic> r) {
    final st = '${r['status']}';
    final failed = st == 'failed';
    return Card(
      child: ListTile(
        title: Text('طلب #${r['order_number']}  •  ${r['amount']} ج.م'),
        subtitle: Text('${_statusAr[st] ?? st}${failed && r['error'] != null ? ' (${r['error']})' : ''}  •  محاولات: ${r['attempts']}'),
        trailing: failed ? TextButton(onPressed: _busy ? null : () => _retry(r), child: const Text('إعادة المحاولة')) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('الاستردادات', actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final rows = ((j as Map)['refunds'] as List).cast<Map<String, dynamic>>();
            if (rows.isEmpty) return emptyState('مفيش استردادات لسه.');
            return ListView(padding: pagePad(context, top: 8), children: [for (final r in rows) _card(r)]);
          },
        ),
      ),
    ]);
  }
}
