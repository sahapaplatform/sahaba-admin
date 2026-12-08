import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/presentation/order_dialog.dart';
import 'orders_dialogs_fakes.dart';

/// رد الـAPI الحقيقي للطلب #332: الصنف 135 وإضافة «بيكون» 15 في مصفوفة
/// `modifiers` لوحدها (فلوسها مش جوّه `total_price` بتاع الصنف)، والـsubtotal
/// 150. السطر كان بيعرض 135 جنب اسم فيه «بيكون» — يعني ناقص 15 ومش بيجمع مع
/// الإجمالي.
const kOrder332 = <String, dynamic>{
  'id': 'ec025f5b-c6b8-4343-845c-64d48badca2b',
  'order_number': '332',
  'status': 'delivered',
  'order_type': 'pickup',
  'customer_name': 'أحمد تيست',
  'customer_phone': '01000000123',
  'restaurant_id': 'eb1c0af7-65bb-413b-925b-7273807135a5',
  'payment_method': 'card',
  'payment_status': 'paid',
  'created_at': '2026-12-07T20:58:51.533Z',
  'delivery_by': 'restaurant',
  'subtotal': '150.00',
  'delivery_fee': '0.00',
  'service_fee': '6.00',
  'coupon_discount': '0.00',
  'total': '156.00',
  'items': [
    {
      'name': 'برجر دبل بدون صورة',
      'quantity': 1,
      'unit_price': 135,
      'total_price': 135,
      'variant': null,
      'notes': null,
      'modifiers': [
        {'name': 'بيكون', 'unit_price': 15, 'total_price': 15},
      ],
    },
  ],
};

void main() {
  testWidgets('سطر الصنف بيعرض فلوس الإضافة ويجمع مع الإجمالي', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: OrderDialog(kOrder332,
            repo: FakeOrderStatusRepo(),
            courierBoxRepo: FakeCourierBoxRepo(),
            blockPhoneRepo: FakeBlockPhoneRepo()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // الإضافة بفلوسها.
    expect(find.textContaining('بيكون 15 ج.م'), findsOneWidget);
    // سطر الصنف = 135 + 15 = 150 (زي الـsubtotal)، مش 135 لوحده.
    // 150 مرة في سطر الصنف ومرة في الـsubtotal.
    expect(find.text('150 ج.م'), findsNWidgets(2));
    expect(find.text('135 ج.م'), findsNothing);
    // والإجمالي زي ما هو.
    expect(find.text('156 ج.م'), findsWidgets);
  });
}
