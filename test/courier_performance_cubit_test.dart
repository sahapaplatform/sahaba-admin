import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/couriers/state/courier_performance_cubit.dart';
import 'courier_performance_page_golden_test.dart' show FakePerformanceRepo;

void main() {
  // 2026-12-07 23:30 UTC = 2026-12-08 01:30 بتوقيت القاهرة
  final clock = () => DateTime.utc(2026, 12, 7, 23, 30);

  test('الافتراضى ٧ أيام والفترة بتوقيت القاهرة والاتنين داخلين', () async {
    final repo = FakePerformanceRepo();
    final c = CourierPerformanceCubit(repo: repo, now: clock);
    expect(c.state.days, 7);
    expect(repo.calls, ['2026-12-02..2026-12-08']);
    await c.close();
  });

  test('setDays بيغيّر الفترة وبيحمّل تانى', () async {
    final repo = FakePerformanceRepo();
    final c = CourierPerformanceCubit(repo: repo, now: clock);
    c.setDays(1);
    expect(c.state.days, 1);
    c.setDays(30);
    expect(repo.calls, ['2026-12-02..2026-12-08', '2026-12-08..2026-12-08', '2026-11-09..2026-12-08']);
    await c.close();
  });
}
