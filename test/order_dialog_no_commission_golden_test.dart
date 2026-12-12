import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/presentation/order_dialog.dart';
import 'orders_dialogs_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('order_dialog — طلب من غير عمولة ومن غير محافظة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    // نفس الطلب بس من غير قيد عمولة (null زي #7 القديمة) ومن غير snapshot
    // محافظة — عشان السطور البديلة تبان: «مفيش خطة عمولة على المتجر» و
    // «مش مسجّلة وقت الطلب».
    final o = {...kOrderSample}
      ..remove('commission_amount')
      ..remove('commission_base')
      ..remove('governorate_name_snapshot');
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OrderDialog(o, repo: FakeOrderStatusRepo(), courierBoxRepo: FakeCourierBoxRepo(), blockPhoneRepo: FakeBlockPhoneRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/order_dialog_no_commission.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
