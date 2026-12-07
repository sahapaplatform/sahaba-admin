import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/couriers/state/courier_location_cubit.dart';
import 'courier_location_golden_test.dart' show FakeLocationRepo;

void main() {
  test('بيحمّل مكان الطلب أول ما يتعمل، والتحميل التانى بيطلب تانى', () async {
    final repo = FakeLocationRepo();
    final c = CourierLocationCubit('o1', repo: repo);
    expect(((await c.state.data) as Map)['state'], 'on_the_way');
    expect(repo.calls, ['o1']);
    c.load();
    expect(repo.calls, ['o1', 'o1']);
    await c.close();
  });
}
