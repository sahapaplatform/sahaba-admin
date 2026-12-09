import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

import 'package:url_launcher/url_launcher.dart';

import 'blocked_phones.dart';
import 'courier_box.dart';
import '../domain/block_phone_repo.dart';
import '../domain/courier_box_repo.dart';
import '../domain/order_status_repo.dart';
import '../state/order_dialog_cubit.dart';

class OrderDialog extends StatelessWidget {
  final Map<String, dynamic> o;

  /// بيتبدّلوا بـfake فى الاختبارات.
  final OrderStatusRepo? repo;
  final CourierBoxRepo? courierBoxRepo;
  final BlockPhoneRepo? blockPhoneRepo;
  const OrderDialog(
    this.o, {
    super.key,
    this.repo,
    this.courierBoxRepo,
    this.blockPhoneRepo,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OrderDialogCubit(o['id'] as String, repo: repo),
    child: _OrderDialogView(
      o,
      courierBoxRepo: courierBoxRepo,
      blockPhoneRepo: blockPhoneRepo,
    ),
  );
}

class _OrderDialogView extends StatefulWidget {
  final Map<String, dynamic> o;
  final CourierBoxRepo? courierBoxRepo;
  final BlockPhoneRepo? blockPhoneRepo;
  const _OrderDialogView(this.o, {this.courierBoxRepo, this.blockPhoneRepo});

  @override
  State<_OrderDialogView> createState() => _OrderDialogViewState();
}

class _OrderDialogViewState extends State<_OrderDialogView> {
  Map<String, dynamic> get o => widget.o;
  CourierBoxRepo? get courierBoxRepo => widget.courierBoxRepo;
  BlockPhoneRepo? get blockPhoneRepo => widget.blockPhoneRepo;

  /// بعد أي إسناد/سحب من صندوق المندوب، سطر «الطلب مستني مندوب» لازم يتحدّث في نفس اللحظة.
  /// قبل كده كان بيفضل ظاهر بعد الإسناد لحد ما الأدمن يقفل الطلب ويفتحه تاني (اتشاف حي على #404).
  void _onCourierChanged(bool hasCourier) {
    o['needs_courier'] = !hasCourier;
    if (mounted) setState(() {});
  }

  Future<void> _set(BuildContext context, String s) async {
    final nav = Navigator.of(context);
    final r = await context.read<OrderDialogCubit>().setStatus(s);
    if (!context.mounted) return;
    switch (r) {
      // الإلغاء محتاج سبب: بنقفل الطلب ونسأل في الصفحة، مش dialog فوق dialog
      case OrderCancelRequested():
        nav.pop('cancel-request');
      case OrderStatusChanged():
        nav.pop(true);
      case OrderStatusFailed(:final message):
        toast(context, message, error: true);
    }
  }

  Widget _row(String k, dynamic v) => v == null || '$v'.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppSizes.colSm,
                child: Text(k, style: const TextStyle(color: kInkMuted)),
              ),
              Expanded(child: SelectableText('$v')),
            ],
          ),
        );

  /// سطر الصنف. الإضافات (modifiers) بتيجي من الـAPI في مصفوفة لوحدها وفلوسها
  /// **مش** جوّه `total_price` بتاع الصنف (طلب #332: الصنف 135 + بيكون 15 =
  /// 150 = subtotal). فالسطر بقى بيعرض فلوس الإضافات جنب اسمها، والمبلغ اللي
  /// جنبه = الصنف + إضافاته، عشان السطر يجمع مع الإجمالي بدل ما يبان ناقص.
  Widget _itemRow(Map<String, dynamic> it) {
    final mods = ((it['modifiers'] as List?) ?? const []).cast<dynamic>();
    num modsTotal = 0;
    final modNames = <String>[];
    for (final m in mods) {
      if (m is Map) {
        final p = numOf(m['total_price'] ?? m['unit_price']);
        modsTotal += p;
        modNames.add(p > 0 ? '${m['name']} ${money(p)}' : '${m['name']}');
      } else {
        modNames.add('$m');
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${it['quantity']} × ${it['name']}${it['variant'] != null ? ' (${it['variant']})' : ''}'
              '${modNames.isNotEmpty ? '\n   + ${modNames.join(kCommaSeparator)}' : ''}'
              '${it['notes'] != null ? '\n   ملاحظة: ${it['notes']}' : ''}',
            ),
          ),
          Text(money(numOf(it['total_price']) + modsTotal)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = (o['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final addr = [
      o['delivery_address'],
      if (o['building_number'] != null) 'عمارة ${o['building_number']}',
      if (o['floor_number'] != null) 'دور ${o['floor_number']}',
      if (o['apartment_number'] != null) 'شقة ${o['apartment_number']}',
      o['address_landmark'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(kCommaSeparator);
    final status = '${o['status']}';
    final busy = context.select((OrderDialogCubit c) => c.state.busy);
    return FormDialog(
titleWidget: Row(
        children: [
          Text('طلب #${o['order_number']}'),
          const SizedBox(width: AppSpacing.md),
          StatusChip(status),
        ],
      ),
width:  AppSizes.dialogLg,
scroll: true,
cancelLabel: kAuditActionCancel,
confirmLabel: kClose,
onConfirm: () => Navigator.pop(context, false),
child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(kAuditActorCustomer, o['customer_name']),
              _row(kPhone, o['customer_phone']),
              if (o['restaurant_id'] is String && o['customer_phone'] is String)
                BlockPhoneButton(
                  restaurantId: o['restaurant_id'] as String,
                  phone: o['customer_phone'] as String,
                  repo: blockPhoneRepo,
                ),
              _row(
                kType,
                o['order_type'] == 'delivery' ? kDeliveryType : kPickup,
              ),
              if (o['delivery_lat'] != null && o['delivery_lng'] != null)
                _row(kDistance, '${o['delivery_distance_km'] ?? '-'} كم'),
              if (o['delivery_lat'] != null && o['delivery_lng'] != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse(
                        'https://www.google.com/maps?q=${o['delivery_lat']},${o['delivery_lng']}',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text(kOpenCustomerMap),
                  ),
                ),
              // المحافظة اللي الطلب اتسجل عليها (snapshot وقت الطلب، مش المحافظة الحالية للمتجر).
              _row(
                kGovernorate,
                o['governorate_name_snapshot'] ?? kGovernorateNotSnapshotted,
              ),
              _row(kAddress, addr),
              _row(kNotes, o['customer_notes']),
              _row(
                kPayment,
                '${payMethodAr['${o['payment_method']}'] ?? o['payment_method']} - ${payStatusAr['${o['payment_status']}'] ?? o['payment_status']}',
              ),
              // refund_pending: الفلوس راجعة أو في الطريق، والأوردر نفسه زي ما هو.
              if ('${o['payment_status']}' == 'refund_pending')
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    '$kRefundInProgress — $kRefundOrderUntouched',
                    style: const TextStyle(
                        fontSize: AppText.sizeXs, color: kOrangeDeep, height: 1.5),
                  ),
                ),
              // عمولة الطلب جاية من الـAPI (v291) — عرض بس، مفيش أي حساب هنا.
              // null معناها مفيش قيد عمولة على المتجر، مش صفر.
              if (o['commission_amount'] == null)
                _row(kOrderCommission, kNoCommissionPlan)
              else ...[
                _row(kOrderCommission, money(o['commission_amount'])),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    o['commission_base'] == null
                        ? kCommissionBaseBeforeCoupon
                        : '$kCommissionBaseBeforeCoupon — ${money(o['commission_base'])}',
                    style: const TextStyle(
                        fontSize: AppText.sizeXs, color: kInkSoft),
                  ),
                ),
              ],
              _row(kTime, dt(o['created_at'])),
              _row(kCancelReason, o['cancellation_reason']),
              const Divider(height: 24),
              for (final it in items) _itemRow(it),
              const Divider(height: 24),
              _row(kSubtotal, money(o['subtotal'])),
              _row(kDelivery, money(o['delivery_fee'])),
              if (numOf(o['service_fee']) > 0)
                _row(kServiceFee, money(o['service_fee'])),
              if (numOf(o['coupon_discount']) > 0)
                _row(
                  kDiscount,
                  '- ${money(o['coupon_discount'])} ${o['coupon_code_snapshot'] ?? ''}',
                ),
              _row(kTotal, money(o['total'])),
              _row(
                kDeliveryBy,
                o['delivery_by'] == 'sahaba'
                    ? kDeliveryBySahaba
                    : o['delivery_by'] == 'restaurant'
                    ? kDeliveryByStore
                    : kDeliveryByUnset,
              ),
              if (o['needs_courier'] == true)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    kNeedsCourierBadge,
                    style: const TextStyle(
                      color: kDanger,
                      fontWeight: FontWeight.w700,
                      fontSize: AppText.sizeXs,
                    ),
                  ),
                ),
              if (o['delivery_by'] != 'sahaba' &&
                  status != 'delivered' &&
                  status != 'cancelled')
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    kAssignSahabaOnlyTip,
                    style: const TextStyle(
                      color: kInkMuted,
                      fontSize: AppText.sizeXs,
                    ),
                  ),
                ),
              CourierBox('${o['id']}', status,
                  repo: courierBoxRepo,
                  showDeliveryBySwitch: true,
                  onCourierChanged: _onCourierChanged),
              const SizedBox(height: AppSpacing.lg),
              if (status != 'delivered' && status != 'cancelled') ...[
                const Text(
                  kChangeStatus,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in orderStatuses.where(
                      (s) => s != 'new' && s != status,
                    ))
                      OutlinedButton(
                        onPressed: busy ? null : () => _set(context, s),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: statusColor[s],
                        ),
                        child: Text(statusAr[s]!),
                      ),
                  ],
                ),
              ],
            ],
          ));
  }
}
