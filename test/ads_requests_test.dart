import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/core/network/api.dart';
import 'package:sahaba_admin/features/ads/state/ads_requests_cubit.dart';

import 'ads_requests_fakes.dart';

void main() {
  test('التحميل: بيجيب الطلبات المستنية من الـAPI', () async {
    final repo = FakeAdsRequestsRepo();
    final cubit = AdsRequestsCubit(repo: repo);
    final l = await cubit.state.requests!;
    expect(l.length, 2);
    expect(repo.calls, ['pending']);
  });

  test('الموافقة: بتمشى على مسار التحصيل بنفس المبلغ والمرجع', () async {
    final repo = FakeAdsRequestsRepo();
    final cubit = AdsRequestsCubit(repo: repo);
    await cubit.state.requests;
    final r = await cubit.approve(
      kAdsRequestsSample.first,
      amount: 75,
      ref: 'TRX-1',
      paidOn: '2026-12-07',
    );
    expect(r!.$2, isFalse);
    expect(repo.calls, contains('approve c1 75 TRX-1 2026-12-07'));
    // بعد النجاح القايمة بتترجع تتحمّل
    expect(repo.calls.where((c) => c == 'pending').length, 2);
    expect(cubit.state.busyId, isNull);
  });

  test('الرفض: بينادى route الرفض ويرجّع رسالة النجاح', () async {
    final repo = FakeAdsRequestsRepo();
    final cubit = AdsRequestsCubit(repo: repo);
    await cubit.state.requests;
    final r = await cubit.reject(kAdsRequestsSample[1]);
    expect(r!.$2, isFalse);
    expect(repo.calls, contains('reject c2 []'));
  });

  test('الرفض لما الـroute مش موجود: خطأ السيرفر بيوصل زى ما هو ومفيش تحديث محلى', () async {
    final repo = FakeAdsRequestsRepo()
      ..failWith = ApiException('NOT_FOUND', 404);
    final cubit = AdsRequestsCubit(repo: repo);
    final before = cubit.state.requests;
    await before;
    final r = await cubit.reject(kAdsRequestsSample.first);
    expect(r!.$2, isTrue);
    expect(r.$1, isNotEmpty);
    // القايمة ما اتغيّرتش: الطلب لسه ظاهر ومحدش افترض إنه اترفض
    expect(identical(cubit.state.requests, before), isTrue);
    expect(repo.calls.where((c) => c == 'pending').length, 1);
  });

  test('الموافقة بخطأ من السيرفر: رسالة الخطأ ومفيش تحميل جديد', () async {
    final repo = FakeAdsRequestsRepo()
      ..failWith = ApiException('INVALID_REQUEST', 400);
    final cubit = AdsRequestsCubit(repo: repo);
    await cubit.state.requests;
    final r = await cubit.approve(kAdsRequestsSample.first, amount: 75, ref: 'X');
    expect(r!.$2, isTrue);
    expect(repo.calls.where((c) => c == 'pending').length, 1);
  });

  test('409 CAMPAIGN_NOT_PENDING و404 CAMPAIGN_NOT_FOUND ليهم نص عربى', () async {
    final repo = FakeAdsRequestsRepo()
      ..failWith = ApiException('CAMPAIGN_NOT_PENDING', 409);
    final cubit = AdsRequestsCubit(repo: repo);
    await cubit.state.requests;
    final a = await cubit.reject(kAdsRequestsSample.first);
    expect(a!.$1, kAdsRequestNotPending);
    repo.failWith = ApiException('CAMPAIGN_NOT_FOUND', 404);
    final b = await cubit.reject(kAdsRequestsSample.first);
    expect(b!.$1, kAdsRequestGone);
  });

  test('مفيش إجراءين فى نفس الوقت', () async {
    final repo = FakeAdsRequestsRepo();
    final cubit = AdsRequestsCubit(repo: repo);
    await cubit.state.requests;
    final a = cubit.approve(kAdsRequestsSample.first, amount: 75, ref: 'A');
    final b = cubit.reject(kAdsRequestsSample[1]);
    final ra = await a;
    final rb = await b;
    expect(ra, isNotNull);
    expect(rb, isNull); // التانى اترفض لأنه كان فيه شغل شغال
  });
}
