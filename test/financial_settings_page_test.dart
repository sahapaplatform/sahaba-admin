import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/financial_settings/domain/financial_settings.dart';
import 'package:sahaba_admin/features/financial_settings/domain/financial_settings_repo.dart';
import 'package:sahaba_admin/features/financial_settings/presentation/financial_settings_page.dart';

class FakeFinancialSettingsRepo implements FinancialSettingsRepo {
  FakeFinancialSettingsRepo(this.snapshot);
  final FinancialSettingsSnapshot snapshot;
  int loads = 0;
  @override
  Future<FinancialSettingsSnapshot> load() async {
    loads++;
    return snapshot;
  }

  final saved = <Map<String, String>>[];

  @override
  Future<void> save(Map<String, String> body) async => saved.add(body);

  @override
  void clearCache() {}
}

final _vals = <String, String>{
  'fees.customer_pct': '2',
  'fees.customer_fixed': '3',
  'fees.gateway_pct': '3',
  'fees.gateway_fixed': '3',
  'tax.default_pct': '0',
  'ads.daily_price': '15',
  'ads.all_daily_price': '40',
  'ads.min_days': '3',
  'ads.block_title': 'مطاعم مميزة',
  'customer_delivery_max_km': '15',
  'customer_delivery:default': '{"base":15,"per_km":3}',
  'courier_pay:default': '{"pickup_fee":5,"per_km_pickup":2,"per_km_delivery":2,"delivery_fee":18,"order_fee":7}',
  'merchant_debt_cap': '500',
  'subscription_grace_days': '7',
};

final _govs = <Map<String, dynamic>>[
  {'id': 1, 'name_ar': 'القاهرة'},
  {'id': 2, 'name_ar': 'الجيزة'},
];

Future<void> _open(WidgetTester tester, FakeFinancialSettingsRepo repo,
    {Size size = const Size(1100, 4200)}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(fontFamily: 'Cairo'),
    home: Scaffold(
      body: FinancialSettingsPage(
        repo: repo,
        onOpen: (p) => opened.add(p),
      ),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

final opened = <String>[];

void main() {
  setUp(opened.clear);

  testWidgets('الشاشة بترسم كل مجموعة وكل رقم بقيمته ومفتاحه', (tester) async {
    final repo = FakeFinancialSettingsRepo(buildFinancialSettings(_vals, _govs));
    await _open(tester, repo);

    expect(find.text(kNavFinancialSettings), findsOneWidget);
    expect(find.text(kFinNote), findsOneWidget);
    for (final g in [
      kFinGroupFees,
      kFinGroupGateway,
      kFinGroupTax,
      kFinGroupAds,
      kFinGroupCustomerDelivery,
      kFinGroupCourierPay,
      kFinGroupLimits,
    ]) {
      expect(find.text(g), findsOneWidget, reason: g);
    }
    expect(find.text('3 ج.م'), findsWidgets);
    expect(find.text('2%'), findsOneWidget);
    expect(find.text('40 ج.م'), findsOneWidget);
    expect(find.text('القاهرة'), findsWidgets);
    // المفتاح مكتوب في الشاشة عشان أي رقم يتتبع لمصدره
    expect(find.text('fees.customer_pct'), findsOneWidget);
    expect(find.text('customer_delivery_max_km'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('المفاتيح اللي مالهاش شاشة تحرير بيتقال عليها صريح ومفيش لها زرار', (tester) async {
    final repo = FakeFinancialSettingsRepo(buildFinancialSettings(_vals, _govs));
    await _open(tester, repo);

    expect(find.text(kFinEditedHere), findsNWidgets(5));
    // مفيش أي أيقونة تعديل جنب أي صف — الشاشة قراءة بس
    expect(find.byIcon(AppIcons.edit), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('زرار تعديل المجموعة بيودي على الشاشة المالكة', (tester) async {
    final repo = FakeFinancialSettingsRepo(buildFinancialSettings(_vals, _govs));
    await _open(tester, repo);

    // مجموعة «رسوم العميل» عنوانها هو نفس اسم الشاشة المالكة، فالزرار «روح للتعديل» بس.
    await tester.tap(find.text(kFinGoEdit).first);
    await tester.pump();
    expect(opened, ['settings']);

    await tester.tap(find.text('$kFinGoEdit · $kNavCustomerDelivery').first);
    await tester.pump();
    expect(opened, ['settings', 'customer-delivery']);

    await tester.tap(find.text('$kFinGoEdit · $kNavCourierPay').first);
    await tester.pump();
    expect(opened, ['settings', 'customer-delivery', 'courier-pay']);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('الحفظ بيرفض الرقم السالب ويحفظ الرقم الصح', (tester) async {
    final repo = FakeFinancialSettingsRepo(buildFinancialSettings(_vals, _govs));
    await _open(tester, repo);

    final field = find.byType(TextField).first;
    await tester.enterText(field, '-5');
    await tester.tap(find.byIcon(Icons.check_circle_outline).first);
    await tester.pump();
    expect(find.text(kFinErrNegative), findsOneWidget);
    expect(repo.saved, isEmpty);

    await tester.enterText(field, '20');
    await tester.tap(find.byIcon(Icons.check_circle_outline).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.saved, [
      {'ads.daily_price': '20'}
    ]);
    // توست «اتحفظ» عنده مؤقت ٣.٥ ثانية — بيتفضّى قبل ما التست يقفل.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpWidget(const SizedBox());
  });
}
