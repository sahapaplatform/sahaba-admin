import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/billing/domain/billing_repo.dart';
import 'package:sahaba_admin/features/billing/presentation/billing_page.dart';

class _FakeRepo implements BillingRepo {
  @override
  Future<Map<String, dynamic>> month(DateTime m) async => {
        'totals': {
          'delivered_orders': 148,
          'commission': 3250.5,
          'delivery_fees': 1180.0,
          'payment_fees': 240.25,
          'partner_food_credit': 640.0,
          'subscription_fees': 900.0,
        },
        'restaurants': [
          {
            'short_no': 12,
            'name': 'مطعم النخيل',
            'branch_name': 'سموحة',
            'plan_name': 'برو',
            'delivered_orders': 62,
            'month_commission': 1450.0,
            'month_delivery_fees': 520.0,
            'month_food_credit': 0,
            'balance': 970.0,
            'is_partner': false,
          },
          {
            'short_no': 34,
            'name': 'كافيه الشاطئ',
            'branch_name': null,
            'plan_name': null,
            'delivered_orders': 21,
            'month_commission': 410.0,
            'month_delivery_fees': 120.0,
            'month_food_credit': 640.0,
            'balance': -330.5,
            'is_partner': true,
          },
        ],
      };

  @override
  void clearCache() {}
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('التقارير المالية — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(900, 820));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: BillingPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/billing_page.png'));
  });
}
