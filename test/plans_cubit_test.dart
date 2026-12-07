import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/plans/state/plans_cubit.dart';
import 'plans_page_golden_test.dart' show FakePlansRepo;

void main() {
  test('بيحمّل أول ما يتعمل', () async {
    final repo = FakePlansRepo();
    final c = PlansCubit(repo: repo);
    expect((await c.state.plans)!.length, 3);
    expect(repo.loads, 1);
    await c.close();
  });

  test('reload بيمسح الكاش وبيحمّل تانى', () async {
    final repo = FakePlansRepo();
    final c = PlansCubit(repo: repo);
    await c.reload();
    expect(repo.cleared, 1);
    expect(repo.loads, 2);
    await c.close();
  });
}
