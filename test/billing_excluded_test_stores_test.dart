import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/billing/domain/billing_repo.dart';
import 'package:sahaba_admin/features/billing/presentation/billing_page.dart';

/// `private.finance_overview` بيستثني المتاجر التجريبية من أرقام الشهر وبيرجّع عدّهم في
/// `excluded_test_restaurants`. الشاشة لازم تقول العدد ده، وإلا الرقم بيبان ناقص من غير سبب.
class _FakeRepo implements BillingRepo {
  _FakeRepo(this.excluded);
  final int? excluded;

  @override
  Future<Map<String, dynamic>> month(DateTime m) async => {
        'totals': {
          'delivered_orders': 148,
          'commission': 3250.5,
          'delivery_fees': 1180.0,
          'payment_fees': 240.25,
          'partner_food_credit': 640.0,
          'subscription_fees': 0,
        },
        if (excluded != null) 'excluded_test_restaurants': excluded,
        'restaurants': <Map<String, dynamic>>[],
      };

  @override
  void clearCache() {}
}

Future<void> _pump(WidgetTester tester, int? excluded) async {
  await tester.binding.setSurfaceSize(const Size(900, 900));
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: BillingPage(repo: _FakeRepo(excluded)))));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('عدد المتاجر التجريبية المستثناة بيتقال تحت الإجماليات', (tester) async {
    await _pump(tester, 32);
    expect(find.textContaining('$kExcludedTestStores 32 $kExcludedTestStoresNote'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('من غير عدّاد أو بعدّاد صفر: مفيش سطر مستثنى', (tester) async {
    await _pump(tester, null);
    expect(find.textContaining(kExcludedTestStoresNote), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await _pump(tester, 0);
    expect(find.textContaining(kExcludedTestStoresNote), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
