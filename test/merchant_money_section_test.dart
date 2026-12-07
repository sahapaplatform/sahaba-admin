import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/merchant_money/domain/merchant_money.dart';
import 'package:sahaba_admin/features/merchant_money/domain/merchant_money_repo.dart';
import 'package:sahaba_admin/features/merchant_money/presentation/merchant_money_section.dart';

class FakeMoneyRepo implements MerchantMoneyRepo {
  FakeMoneyRepo({this.movements = const []});
  final List<MerchantMovement> movements;
  final calls = <String>[];
  Map<String, dynamic> last = {};

  @override
  Future<MerchantMoneyPage> load(String restaurantId) async =>
      (movements: movements, toSahaba: 120, toMerchant: 45);

  @override
  Future<String> recordPayment({
    required String restaurantId,
    required String direction,
    required num amount,
    required String method,
    required String reference,
    String? paidAt,
    String? note,
  }) async {
    last = {'direction': direction, 'amount': amount, 'method': method, 'reference': reference};
    calls.add('payment');
    return 'pay-1';
  }

  @override
  Future<String> recordCarry({
    required String restaurantId,
    required num amount,
    required String periodMonth,
    String? note,
  }) async {
    last = {'amount': amount, 'period': periodMonth};
    calls.add('carry');
    return 'carry-1';
  }

  @override
  void clearCache() {}
}

Future<void> _open(WidgetTester tester, FakeMoneyRepo repo,
    {Size size = const Size(900, 1200)}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(fontFamily: 'Cairo'),
    home: Scaffold(
      body: SingleChildScrollView(
        child: MerchantMoneySection(restaurantId: 'r1', repo: repo),
      ),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('زرارين اتجاه + ترحيل، والإجماليين سطرين منفصلين', (tester) async {
    final repo = FakeMoneyRepo();
    await _open(tester, repo);

    expect(find.text(kMoneyDirToSahabaLabel), findsOneWidget);
    expect(find.text(kMoneyDirToMerchantLabel), findsOneWidget);
    expect(find.text(kMoneyCarryButton), findsOneWidget);
    expect(find.text(kMoneyTotalToSahaba), findsOneWidget);
    expect(find.text(kMoneyTotalToMerchant), findsOneWidget);
    expect(find.text('120 ج.م'), findsOneWidget);
    expect(find.text('45 ج.م'), findsOneWidget);
    expect(find.text(kMoneyEmpty), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('الدفتر مبيتعدّلش: مفيش أيقونة تعديل ولا حذف على الحركات', (tester) async {
    final repo = FakeMoneyRepo(movements: [
      (
        id: 'm1',
        direction: kMoneyDirMerchantToSahaba,
        amount: 100,
        method: 'bank_transfer',
        reference: 'TRX-9',
        paidAt: '2026-12-07T10:00:00Z',
        note: '',
        createdBy: 'admin',
      ),
    ]);
    await _open(tester, repo);

    expect(find.byIcon(AppIcons.edit), findsNothing);
    expect(find.byIcon(AppIcons.delete), findsNothing);
    expect(find.textContaining('TRX-9'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('مفيش حفظ من غير مرجع — الفورم بيفضل مفتوح والـrepo مااتنادىش', (tester) async {
    final repo = FakeMoneyRepo();
    await _open(tester, repo);

    await tester.tap(find.text(kMoneyDirToMerchantLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField).first, '50');
    await tester.tap(find.text(kSave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, isEmpty);
    expect(find.text(kMoneyReferenceRequired), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('لما المبلغ والمرجع تمام، الحركة بتتبعت بالاتجاه الصحيح', (tester) async {
    final repo = FakeMoneyRepo();
    await _open(tester, repo);

    await tester.tap(find.text(kMoneyDirToMerchantLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField).first, '75.5');
    await tester.enterText(find.byType(TextField).at(1), 'TRX-77');
    await tester.tap(find.text(kSave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.calls, ['payment']);
    expect(repo.last['direction'], kMoneyDirSahabaToMerchant);
    expect(repo.last['amount'], 75.5);
    expect(repo.last['reference'], 'TRX-77');
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpWidget(const SizedBox());
  });
}
