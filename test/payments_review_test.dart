import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/payments/presentation/payments_page.dart';
import 'package:sahaba_admin/features/payments/state/payments_cubit.dart';

import 'payments_fakes.dart';

Widget _app(FakePaymentsRepo repo) => MaterialApp(
  theme: ThemeData(fontFamily: 'Cairo'),
  home: Scaffold(body: PaymentsPage(repo: repo)),
);

Future<void> _open(WidgetTester tester, FakePaymentsRepo repo) async {
  await tester.binding.setSurfaceSize(const Size(900, 800));
  await tester.pumpWidget(_app(repo));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// بيقفل الاختبار نضيف: بيخلّص تايمر الـSnackBar وبعدها بيشيل الشجرة.
Future<void> _end(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  group('PaymentsCubit.refund', () {
    test('الاسترداد بينادى الـrepo، بيمسح الكاش، ويرجّع رسالة نجاح', () async {
      final repo = FakePaymentsRepo();
      final c = PaymentsCubit(repo: repo);
      await c.state.future;
      repo.calls.clear();

      final (msg, isError) = await c.refund(kPaymentsSample[3], fundedBy: 'store');

      expect(isError, isFalse);
      expect(msg, kPayRefundSent);
      expect(repo.calls, contains('refund aa32 funded_by=store'));
      expect(repo.calls, contains('clear'));
      expect(repo.calls, contains('payments all'));
      expect(c.state.busy, isFalse);
      await c.close();
    });

    test('order_untouched من السيرفر بيطمّن إن الأوردر ماتغيّرش', () async {
      final repo = FakePaymentsRepo()
        ..refundReply = const {'ok': true, 'order_untouched': true};
      final c = PaymentsCubit(repo: repo);
      await c.state.future;

      final (msg, isError) = await c.refund(kPaymentsSample[3], fundedBy: 'sahaba');

      expect(isError, isFalse);
      expect(msg, '$kPayRefundSent — $kRefundOrderUntouched');
      expect(repo.calls, contains('refund aa32 funded_by=sahaba'));
      await c.close();
    });

    test('فشل عادى بيرجّع رسالة خطأ مش استثناء', () async {
      final repo = FakePaymentsRepo()..failRefundWith = Exception('رفض');
      final c = PaymentsCubit(repo: repo);
      await c.state.future;

      final (msg, isError) = await c.refund(kPaymentsSample[3], fundedBy: 'store');

      expect(isError, isTrue);
      expect(msg.isNotEmpty, isTrue);
      expect(c.state.busy, isFalse);
      await c.close();
    });

    test('409 REFUND_ALREADY_REQUESTED بيقول إن الاسترداد شغال خلاص', () async {
      final repo = FakePaymentsRepo()..failRefundWith = ApiException('REFUND_ALREADY_REQUESTED', 409);
      final c = PaymentsCubit(repo: repo);
      await c.state.future;

      final (msg, isError) = await c.refund(kPaymentsSample[3], fundedBy: 'store');

      expect(isError, isTrue);
      expect(msg, kPayRefundAlready);
      await c.close();
    });

    test('409 INVALID_STATUS_TRANSITION بيقول إن الدفعة مش تحت المراجعة', () async {
      final repo = FakePaymentsRepo()..failRefundWith = ApiException('INVALID_STATUS_TRANSITION', 409);
      final c = PaymentsCubit(repo: repo);
      await c.state.future;

      final (msg, isError) = await c.refund(kPaymentsSample[3], fundedBy: 'store');

      expect(isError, isTrue);
      expect(msg, kPayRefundNotReview);
      await c.close();
    });

    test('عدّاد «تحتاج مراجعة» بيجي من السيرفر زى ما هو', () async {
      final repo = FakePaymentsRepo(reviewCount: 7);
      final c = PaymentsCubit(repo: repo);

      final payload = await c.state.future;

      expect(payload.reviewCount, 7);
      expect(payload.rows.length, 4);
      await c.close();
    });
  });

  testWidgets('زرار الاسترداد بيظهر على الدفعة اللي تحت المراجعة بس', (tester) async {
    final repo = FakePaymentsRepo();
    await _open(tester, repo);

    expect(find.text(kPayRefund), findsOneWidget);
    // البادج بنصه بالظبط، والفلتر بالنص + العدّاد.
    expect(find.text(kPayUnderReview), findsOneWidget);
    expect(find.textContaining(kPayUnderReview), findsNWidgets(2));
    await _end(tester);
  });

  testWidgets('الفلتر بيورى عدّاد review_count من السيرفر', (tester) async {
    final repo = FakePaymentsRepo(reviewCount: 7);
    await _open(tester, repo);

    expect(find.text('$kPayUnderReview (7) $kReviewScopeAllStores'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('الضغط على الاسترداد بيسأل، والتأكيد بينادى الـrepo', (tester) async {
    final repo = FakePaymentsRepo();
    await _open(tester, repo);

    await tester.tap(find.text(kPayRefund));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // الحوار بيسأل مين اللي هيتحمّل المبلغ الأول — إجبارى على السيرفر.
    expect(find.text(kRefundFundedBy), findsOneWidget);
    expect(find.text(kPayRefundBody), findsOneWidget);
    await tester.tap(find.text(kRefundFundedByStore));
    await tester.pump();

    await tester.tap(find.text(kPayRefund).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('refund aa32 funded_by=store'));
    expect(find.text(kPayRefundSent), findsOneWidget);
    await _end(tester);
  });

  testWidgets('إلغاء الحوار مابيستردش', (tester) async {
    final repo = FakePaymentsRepo();
    await _open(tester, repo);

    await tester.tap(find.text(kPayRefund));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(kBack));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls.where((x) => x.startsWith('refund')), isEmpty);
    await _end(tester);
  });

  testWidgets('فشل الاسترداد بيظهر كرسالة خطأ', (tester) async {
    final repo = FakePaymentsRepo()..failRefundWith = Exception('رفض');
    await _open(tester, repo);

    await tester.tap(find.text(kPayRefund));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(kRefundFundedBySahaba));
    await tester.pump();
    await tester.tap(find.text(kPayRefund).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(kUnexpectedError), findsOneWidget);
    await _end(tester);
  });

  testWidgets('من غير اختيار مين يتحمّل: مفيش نداء ورسالة إجبار', (tester) async {
    final repo = FakePaymentsRepo();
    await _open(tester, repo);

    await tester.tap(find.text(kPayRefund));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(kPayRefund).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(kRefundFundedByRequired), findsOneWidget);
    expect(repo.calls.where((x) => x.startsWith('refund')), isEmpty);
    await _end(tester);
  });

  testWidgets('فلتر «تحتاج مراجعة» بيعرض الصف بتاعها بس', (tester) async {
    final repo = FakePaymentsRepo();
    await _open(tester, repo);

    await tester.tap(find.textContaining(kPayUnderReview).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('990101'), findsOneWidget);
    expect(find.textContaining('1042'), findsNothing);
    await _end(tester);
  });
}
