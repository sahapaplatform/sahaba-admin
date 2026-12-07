import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/restaurants/domain/restaurants_data.dart';

RestaurantsData _data(List<Map<String, dynamic>> subs) =>
    RestaurantsData(const [], subs, const [], const [], const []);

void main() {
  test('الصف النشط بيكسب الملغي حتى لو الملغي بينتهي بعده', () {
    final d = _data([
      {'id': 'a', 'restaurant_id': 'r1', 'status': 'active', 'ends_at': '2027-01-05T00:00:00Z', 'commission_pct': 5},
      {'id': 'c', 'restaurant_id': 'r1', 'status': 'cancelled', 'ends_at': '2027-06-05T00:00:00Z', 'commission_pct': 0},
    ]);
    final s = d.subOf('r1');
    expect(s?['id'], 'a');
    expect(s?['commission_pct'], 5);
  });

  test('لو مفيش نشط، الأحدث انتهاءً', () {
    final d = _data([
      {'id': 'x', 'restaurant_id': 'r1', 'status': 'expired', 'ends_at': '2026-01-01T00:00:00Z'},
      {'id': 'y', 'restaurant_id': 'r1', 'status': 'cancelled', 'ends_at': '2026-09-01T00:00:00Z'},
    ]);
    expect(d.subOf('r1')?['id'], 'y');
  });

  test('اشتراك متجر تاني مش بيتحسب', () {
    final d = _data([
      {'id': 'z', 'restaurant_id': 'r2', 'status': 'active', 'ends_at': '2027-01-01T00:00:00Z'},
    ]);
    expect(d.subOf('r1'), isNull);
  });
}
