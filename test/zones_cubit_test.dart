import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/zones/state/zones_cubit.dart';

import 'zones_fakes.dart';

void main() {
  test('التحميل: المحافظات بتيجي من الـrepo', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    expect(c.state.future, isNotNull);
    final list = await c.state.future!;
    expect(list.length, 2);
    expect(list.first['governorate_name'], 'الإسكندرية');
    expect((list.first['areas'] as List).length, 2);
    expect(repo.calls, contains('list'));
    await c.close();
  });

  test('مفتاح المحافظة: بينادى الـrepo بالـid الرقمى، بيمسح الكاش، ويرجّع رسالة نجاح', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.calls.clear();

    final (msg, isError) = await c.setGovernorateOpen(kCoverageSample[1], true);

    expect(isError, isFalse);
    expect(msg, kCoverageGovOpened);
    expect(repo.calls, contains('gov 1 true'));
    expect(repo.calls, contains('clear'));
    expect(repo.calls, contains('list'));
    expect(c.state.busy, isFalse);
    await c.close();
  });

  test('قفل محافظة مفتوحة بيرجّع رسالة القفل', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;

    final (msg, isError) = await c.setGovernorateOpen(kCoverageSample[0], false);

    expect(isError, isFalse);
    expect(msg, kCoverageGovClosedMsg);
    expect(repo.calls, contains('gov 3 false'));
    await c.close();
  });

  test('مفتاح الحي: بينادى الـrepo ويعيد التحميل', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.calls.clear();
    final area = ((kCoverageSample[0]['areas'] as List).first) as Map<String, dynamic>;

    final (msg, isError) = await c.setAreaOpen(area, false);

    expect(isError, isFalse);
    expect(msg, kCoverageAreaClosedMsg);
    expect(repo.calls, contains('area a1 false'));
    expect(repo.calls, contains('clear'));
    await c.close();
  });

  test('فشل المفتاح بيرجّع رسالة خطأ مش استثناء', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.failWith = Exception('الشبكة وقعت');

    final (msg, isError) = await c.setGovernorateOpen(kCoverageSample[0], false);

    expect(isError, isTrue);
    expect(msg.isNotEmpty, isTrue);
    expect(c.state.busy, isFalse);
    await c.close();
  });

  test('reload بيمسح الكاش ويجيب القايمة تانى', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    final first = c.state.future;
    repo.calls.clear();

    c.reload();

    expect(repo.calls, contains('clear'));
    expect(repo.calls, contains('list'));
    expect(identical(c.state.future, first), isFalse);
    await c.close();
  });

  test('القايمة الفاضية بترجع [] من غير استثناء', () async {
    final repo = FakeZonesRepo(governorates: const []);
    final c = ZonesCubit(repo: repo);
    expect(await c.state.future, isEmpty);
    await c.close();
  });
}
