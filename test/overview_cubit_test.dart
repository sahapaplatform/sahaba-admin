import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/overview/state/overview_cubit.dart';
import 'overview_page_golden_test.dart' show FakeOverviewRepo;

void main() {
  test('بيجمّع التلات قوايم والعدّادات فى خريطة واحدة', () async {
    final c = OverviewCubit(repo: FakeOverviewRepo());
    final d = (await c.state.data)!;
    expect(d['restaurants']!.length, 3);
    expect(d['orders']!.length, 2);
    expect(d['subs']!.length, 1);
    expect(d['counts']!.first['new_count'], 16);
    await c.close();
  });

  test('reload بيمسح الكاش وبيحمّل تانى', () async {
    final repo = FakeOverviewRepo();
    final c = OverviewCubit(repo: repo);
    final first = c.state.data;
    await c.reload();
    expect(repo.cleared, 1);
    expect(identical(c.state.data, first), false);
    await c.close();
  });
}
