import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_stuck_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_stuck_page.dart';

import 'ads_requests_fakes.dart';

class _StuckRepo implements CourierStuckRepo {
  @override
  Future<dynamic> stuck() async => {'orders': []};
  @override
  Future<dynamic> couriers() async => {'couriers': []};
  @override
  Future<void> reassign(String orderId, String courierId) async {}
  @override
  Future<void> close(String orderId) async {}
  @override
  Future<void> failDecision(String orderId, bool approve) async {}
  @override
  Future<void> resetAttempts(String orderId, String purpose) async {}
}

Future<void> _pump(WidgetTester tester, FakeAdsRequestsRepo repo) async {
  await tester.binding.setSurfaceSize(const Size(1100, 900));
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: CourierStuckPage(
          repo: _StuckRepo(),
          adsRepo: repo,
          onOpenAds: () {},
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('طلبات الإعلانات بتظهر جوه الشاشة بعددها', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    expect(find.textContaining(kAdsRequestsTitle), findsOneWidget);
    expect(find.textContaining('(2)'), findsOneWidget);
    expect(find.textContaining('مطعم النخيل'), findsOneWidget);
    expect(find.textContaining('كافيه الشاطئ'), findsOneWidget);
    // «كل التصنيفات» بتتعرض من غير اسم تصنيف
    expect(find.textContaining(kAllCategories), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('الملاحظة بتظهر لو موجودة وتختفي لو الحقل مش موجود', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    expect(find.textContaining('عايزين نبدأ الجمعة'), findsOneWidget);
    expect(find.textContaining(kAdsRequestNote), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('الموافقة بتفتح حوار التحصيل', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    await tester.tap(find.text(kAdsRequestApprove).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(kConfirmCollection), findsOneWidget);
    await tester.tap(find.text(kAuditActionCancel));
    await tester.pump(const Duration(milliseconds: 200));
    expect(repo.calls.where((c) => c.startsWith('approve')), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('الرفض بيتأكد الأول وبعدها بينادى الـroute', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    await tester.tap(find.text(kAdsRequestReject).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(kAdsRequestRejectConfirm), findsOneWidget);
    await tester.tap(find.text(kAdsRequestReject).last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.calls, contains('reject c1 []'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('الرفض لما الـroute مش منشور: خطأ السيرفر بيظهر والطلب بيفضل مكانه',
      (tester) async {
    final repo = FakeAdsRequestsRepo()
      ..failWith = ApiException('NOT_FOUND', 404);
    await _pump(tester, repo);
    await tester.tap(find.text(kAdsRequestReject).first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text(kAdsRequestReject).last);
    await tester.pump(const Duration(milliseconds: 300));
    // الطلب لسه ظاهر — مفيش رفض محلى
    expect(find.textContaining('مطعم النخيل'), findsOneWidget);
    expect(find.textContaining('كافيه الشاطئ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('البحث باسم المتجر بيرشّح الكروت', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    await tester.enterText(find.byType(TextField).first, 'الشاطئ');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('كافيه الشاطئ'), findsOneWidget);
    expect(find.textContaining('مطعم النخيل'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('البحث برقم المتجر (restaurant_id) بيرشّح برضه', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    await tester.enterText(find.byType(TextField).first, 'r1');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('مطعم النخيل'), findsOneWidget);
    expect(find.textContaining('كافيه الشاطئ'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('بحث من غير نتيجة بيقول مفيش', (tester) async {
    final repo = FakeAdsRequestsRepo();
    await _pump(tester, repo);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(kAdsRequestNoMatch), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

}
