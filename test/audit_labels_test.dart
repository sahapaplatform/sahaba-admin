import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/audit/domain/audit_labels.dart';

/// الأكواد دي كلها موجودة فعلًا في audit_logs على اللايف (١٨٦٠ صف) — الحارس
/// بيمنع رجوع الأسماء الإنجليزية الخام اللي خلّت السجل يبان «مش شغال».
void main() {
  test('أكواد السجل بتطلع عربي مفهوم', () {
    const cases = {
      'merchant_code_rotated': 'تدوير كود التاجر',
      'reception_code_changed_directly': 'تغيير كود الاستقبال مباشرة',
      'order_status_changed': 'تغيير حالة الطلب',
      'payment_confirmed': 'تأكيد الدفع',
      'restaurants_created': 'إضافة متجر',
      'discounts_updated': 'تعديل الخصومات',
      'orders_cancelled': 'إلغاء الطلبات',
      'courier_paid': 'دفع المندوب',
      'settlement_paid': 'دفع تسوية',
      'ads_campaign_created': 'إضافة حملة إعلان',
      'complaint_approved': 'موافقة شكوى',
    };
    cases.forEach((code, want) => expect(auditActionText(code), want, reason: code));
  });

  test('مفيش حروف إنجليزي في أي اسم عملية معروف', () {
    const codes = [
      'courier_pay_anomaly',
      'payment_received_for_cancelled_order',
      'payment_order_mismatch',
      'payment_amount_mismatch',
      'duplicate_payment_refund',
      'cash_order_cancelled_by_customer',
      'ads_category_price_changed',
      'ads_campaign_rejected',
      'courier_return_km_missing',
      'courier_zero_pay_allowed',
      'orders_auto_deleted',
      'order_codes_reissued',
      'subscription_renew',
      'billing_charge',
      'complaint_created',
      'restaurant_archived',
      'stale_payments_expired',
      'cancel_refund_queued',
    ];
    for (final c in codes) {
      final t = auditActionText(c);
      expect(RegExp(r'[A-Za-z]').hasMatch(t), isFalse, reason: '$c → $t');
    }
  });

  test('كود مجهول تمامًا بيرجع «عملية إدارية» مش الكود الإنجليزي', () {
    expect(auditActionText('zzz_qqq'), 'عملية إدارية');
  });

  test('مفتاح الإعدادات في السجل بيظهر باسمه البشري مش التقني', () {
    final t = auditDetailsText({
      'details': {'key': 'ads.all_daily_price', 'from': '40', 'to': '45'},
    });
    expect(t.contains('سعر اليوم لكل التصنيفات'), isTrue, reason: t);
    expect(t.contains('ads.all_daily_price'), isFalse, reason: t);
    expect(t.contains('40'), isTrue, reason: t);
    expect(t.contains('45'), isTrue, reason: t);
  });

  test('مفتاح إعدادات مش معروف بيفضل باسمه التقني بدل ما يختفي', () {
    final t = auditDetailsText({
      'details': {'key': 'zzz.new_key', 'from': '1', 'to': '2'},
    });
    expect(t.contains('zzz.new_key'), isTrue, reason: t);
  });

  test('تغيير الحالة في details بيتعرض عربي', () {
    final t = auditDetailsText({
      'details': {'from_status': 'pending', 'to_status': 'accepted'},
    });
    expect(t.contains('قيد الانتظار'), isTrue, reason: t);
    expect(t.contains('مقبول'), isTrue, reason: t);
  });

  test('تعديل بحقول: بيظهر أسماء الحقول بالعربي ومعرّف الفاعل مختصر', () {
    final t = auditDetailsText({
      'details': {'fields': ['name_ar', 'phone', 'zzz_new']},
    });
    expect(t.contains('الاسم بالعربي'), isTrue, reason: t);
    expect(t.contains('الهاتف'), isTrue, reason: t);
    expect(t.contains('zzz_new'), isTrue, reason: t);
    expect(t.contains('name_ar'), isFalse, reason: t);
    expect(auditActorShort({'actor_id': 'abcdef12-3456-7890'}), contains('abcdef12'));
    expect(auditActorShort({}), '');
    expect(auditActorShort({'actor_type': 'platform_admin', 'actor_id': 'abcdef12-3', 'actor_email': 'a@x.com'}), 'a@x.com');
    expect(auditActorShort({'actor_type': 'system', 'actor_id': 'abcdef12-3'}), '');
  });

  test('من غير حالة سابقة: «الحالة: ملغي» من غير سهم ولا شرطة', () {
    final t = auditDetailsText({
      'details': {'to_status': 'cancelled'},
    });
    expect(t.contains('←'), isFalse, reason: t);
    expect(t.contains('—'), isFalse, reason: t);
    expect(t.startsWith('الحالة: '), isTrue, reason: t);
  });

  test('أعمدة المنيو بتتعرض عربي، والمجهول بيفضل تقني، وفيه مسافة قبل «إلى»', () {
    final t = auditDetailsText({
      'details': {'fields': ['description', 'image_url', 'pricing_mode', 'base_price', 'is_available', 'sort_order', 'restaurant_id', 'category_id']},
    });
    expect(RegExp(r'[A-Za-z_]').hasMatch(t), isFalse, reason: t);
    final s2 = auditDetailsText({
      'details': {'key': 'ads.all_daily_price', 'from': '0', 'to': '5'},
    });
    expect(s2.contains('0 إلى 5'), isTrue, reason: s2);
  });

  test('أكواد التجاوز والغرامة بنص عربي محدد', () {
    expect(auditActionText('cancel_penalty_booked'), 'تسجيل غرامة الإلغاء');
    expect(auditActionText('pickup_code_override'), 'تجاوز كود الاستلام');
    expect(auditActionText('override_reason'), 'سبب التجاوز');
  });

  test('صفوف التفاصيل: إعداد من/إلى، حقول، وملاحظة، والمجهول بيتعرض', () {
    final r = auditDetailRows({
      'details': {'key': 'ads.all_daily_price', 'from': '40', 'to': '45', 'note': 'x', 'extra_thing': 7},
    });
    final m = {for (final e in r) e.label: e.value};
    expect(m['من'], '40');
    expect(m['إلى'], '45');
    expect(m['extra_thing'], '7');
    expect(auditDetailRows({}), isEmpty);
    expect(auditDetailRows({'details': {'fields': ['phone']}}).single.value, 'الهاتف');
  });
}
