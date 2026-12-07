// سكرين شوت لتقرير «دخل المنصة» بعد إضافة سطور أجر المندوبين والصافى.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/reports/presentation/platform_income_report.dart';
import 'test_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('دخل المنصة — السطور التفصيلية', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    final months = <Map<String, dynamic>>[
      {
        'month': '2026-10-01',
        'commission': 2100.0,
        'subscription_fees': 900.0,
        'delivery_fees': 640.0,
        'customer_fees': 180.0,
        'courier_payout': 1450.0,
        'delivery_net': -810.0,
        'payment_fees': 210.5,
        'tax_collected': 88.0,
        'delivered_orders': 96,
        'total_income': 3180.0,
      },
      {
        'month': '2026-11-01',
        'commission': 3250.5,
        'subscription_fees': 1200.0,
        'delivery_fees': 980.0,
        'customer_fees': 240.0,
        'courier_payout': 2600.0,
        'delivery_net': -1620.0,
        'payment_fees': 315.25,
        'tax_collected': 140.0,
        'delivered_orders': 148,
        'total_income': 4690.5,
      },
    ];
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Cairo'),
      // التطبيق عربي RTL؛ من غير كده الجولدن بيحاكى LTR والبلوك بيبان على الشمال.
      builder: (ctx, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: PlatformIncomeReport(months: months),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/platform_income.png'));
  });
}
