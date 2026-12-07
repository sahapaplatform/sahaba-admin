// نسخة من حوار الطلب قبل الـrefactor — عشان صورة «قبل». التغييرات: setState بلوك، وAPI تغيير الحالة فاضى، وrepos الـCourierBox والحجب بتتمرّر.
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/core/theme/app_colors.dart';
import 'package:sahaba_admin/features/orders/domain/block_phone_repo.dart';
import 'package:sahaba_admin/features/orders/domain/courier_box_repo.dart';
import 'package:sahaba_admin/features/orders/presentation/block_phone_button.dart';
import 'package:sahaba_admin/features/orders/presentation/courier_box.dart';
import 'package:url_launcher/url_launcher.dart';

class OldOrderDialog extends StatefulWidget {
  final Map<String, dynamic> o;
  final CourierBoxRepo? courierBoxRepo;
  final BlockPhoneRepo? blockPhoneRepo;
  const OldOrderDialog(this.o, {this.courierBoxRepo, this.blockPhoneRepo});
  @override
  State<OldOrderDialog> createState() => _OldOrderDialogState();
}

class _OldOrderDialogState extends State<OldOrderDialog> {
  bool _busy = false;

  Future<void> _set(String s) async {
    // الإلغاء محتاج سبب: بنقفل الطلب ونسأل في الصفحة، مش dialog فوق dialog
    if (s == 'cancelled') {
      Navigator.pop(context, 'cancel-request');
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      await Future<void>.value();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Widget _row(String k, dynamic v) => v == null || '$v'.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 110, child: Text(k, style: const TextStyle(color: Colors.grey))),
            Expanded(child: SelectableText('$v')),
          ]),
        );

  @override
  Widget build(BuildContext context) {
    final o = widget.o;
    final items = (o['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final addr = [
      o['delivery_address'],
      if (o['building_number'] != null) 'عمارة ${o['building_number']}',
      if (o['floor_number'] != null) 'دور ${o['floor_number']}',
      if (o['apartment_number'] != null) 'شقة ${o['apartment_number']}',
      o['address_landmark'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(kCommaSeparator);
    final status = '${o['status']}';
    return AlertDialog(
      title: Row(children: [Text('طلب #${o['order_number']}'), const SizedBox(width: 10), StatusChip(status)]),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _row(kAuditActorCustomer, o['customer_name']),
            _row(kPhone, o['customer_phone']),
            if (o['restaurant_id'] is String && o['customer_phone'] is String)
              BlockPhoneButton(restaurantId: o['restaurant_id'] as String, phone: o['customer_phone'] as String, repo: widget.blockPhoneRepo),
            _row(kType, o['order_type'] == 'delivery' ? kDeliveryType : kPickup),
            if (o['delivery_lat'] != null && o['delivery_lng'] != null)
              _row(kDistance, '${o['delivery_distance_km'] ?? '-'} كم'),
            if (o['delivery_lat'] != null && o['delivery_lng'] != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps?q=${o['delivery_lat']},${o['delivery_lng']}'),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text(kOpenCustomerMap),
                ),
              ),
            _row(kAddress, addr),
            _row(kNotes, o['customer_notes']),
            _row(kPayment, '${payMethodAr['${o['payment_method']}'] ?? o['payment_method']} - ${payStatusAr['${o['payment_status']}'] ?? o['payment_status']}'),
            _row(kTime, dt(o['created_at'])),
            _row(kCancelReason, o['cancellation_reason']),
            const Divider(height: 24),
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(
                    child: Text(
                        '${it['quantity']} × ${it['name']}${it['variant'] != null ? ' (${it['variant']})' : ''}'
                        '${((it['modifiers'] as List?) ?? []).isNotEmpty ? '\n   + ${((it['modifiers'] as List).map((m) => m is Map ? (m['name'] ?? m) : m)).join(kCommaSeparator)}' : ''}'
                        '${it['notes'] != null ? '\n   ملاحظة: ${it['notes']}' : ''}'),
                  ),
                  Text(money(it['total_price'])),
                ]),
              ),
            const Divider(height: 24),
            _row(kSubtotal, money(o['subtotal'])),
            _row(kDelivery, money(o['delivery_fee'])),
            if (numOf(o['service_fee']) > 0) _row(kServiceFee, money(o['service_fee'])),
            if (numOf(o['coupon_discount']) > 0) _row(kDiscount, '- ${money(o['coupon_discount'])} ${o['coupon_code_snapshot'] ?? ''}'),
            _row(kTotal, money(o['total'])),
            CourierBox('${o['id']}', status, repo: widget.courierBoxRepo),
            const SizedBox(height: 16),
            if (status != 'delivered' && status != 'cancelled') ...[
              const Text(kChangeStatus, style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in orderStatuses.where((s) => s != 'new' && s != status))
                  OutlinedButton(
                    onPressed: _busy ? null : () => _set(s),
                    style: OutlinedButton.styleFrom(foregroundColor: statusColor[s]),
                    child: Text(statusAr[s]!),
                  ),
              ]),
            ],
          ]),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(kClose))],
    );
  }
}
