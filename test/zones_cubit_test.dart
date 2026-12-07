import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/zones/state/zones_cubit.dart';

import 'zones_fakes.dart';

void main() {
  test('التحميل: القايمة بتيجي من الـrepo', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    expect(c.state.future, isNotNull);
    final list = await c.state.future!;
    expect(list.length, 2);
    expect(list.first['name_ar'], 'الإسكندرية');
    expect(repo.calls, contains('list'));
    await c.close();
  });

  test('فتح/قفل: بينادى الـrepo، بيمسح الكاش، ويرجّع رسالة نجاح', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.calls.clear();

    final (msg, isError) = await c.setOpen(kZonesSample[1], true);

    expect(isError, isFalse);
    expect(msg, kZoneOpened);
    expect(repo.calls, contains('setOpen z2 true'));
    expect(repo.calls, contains('clear'));
    expect(repo.calls, contains('list'));
    expect(c.state.busy, isFalse);
    await c.close();
  });

  test('قفل منطقة مفتوحة بيرجّع رسالة القفل', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;

    final (msg, isError) = await c.setOpen(kZonesSample[0], false);

    expect(isError, isFalse);
    expect(msg, kZoneClosedMsg);
    expect(repo.calls, contains('setOpen z1 false'));
    await c.close();
  });

  test('فشل الفتح/القفل بيرجّع رسالة خطأ مش استثناء', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.failWith = Exception('الشبكة وقعت');

    final (msg, isError) = await c.setOpen(kZonesSample[0], false);

    expect(isError, isTrue);
    expect(msg.isNotEmpty, isTrue);
    expect(c.state.busy, isFalse);
    await c.close();
  });

  test('المسح: بينادى remove ويعيد التحميل', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.calls.clear();

    final (msg, isError) = await c.remove(kZonesSample[0]);

    expect(isError, isFalse);
    expect(msg, kZoneDeleted);
    expect(repo.calls, contains('remove z1'));
    expect(repo.calls, contains('clear'));
    await c.close();
  });

  test('فشل المسح بيرجّع رسالة خطأ', () async {
    final repo = FakeZonesRepo();
    final c = ZonesCubit(repo: repo);
    await c.state.future;
    repo.failWith = Exception('مش مسموح');

    final (msg, isError) = await c.remove(kZonesSample[0]);

    expect(isError, isTrue);
    expect(msg.isNotEmpty, isTrue);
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
    final repo = FakeZonesRepo(zones: const []);
    final c = ZonesCubit(repo: repo);
    expect(await c.state.future, isEmpty);
    await c.close();
  });
}
