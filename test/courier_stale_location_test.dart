// حراس على «متاح» فى اللوحة: التوزيع بيسأل كمان على آخر موقع أحدث من ١٠ دقايق،
// فلازم الشاشة تقول «متاح — موقعه قديم» بدل ما تدّى انطباع إنه متاح للتوزيع.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/couriers/domain/couriers_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_labels.dart';
import 'package:sahaba_admin/features/couriers/presentation/couriers_page.dart';
import 'package:sahaba_admin/features/orders/state/courier_box_cubit.dart';

final _now = DateTime.utc(2026, 12, 9, 6, 0);

String _ago(Duration d) => _now.subtract(d).toIso8601String();

Map<String, dynamic> _courier({
  bool available = true,
  bool active = true,
  String? lastLocationAt,
  String? currentOrderId,
}) => {
  'id': 'c1',
  'courier_number': 1,
  'name': 'أحمد',
  'is_active': active,
  'is_available': available,
  'current_order_id': currentOrderId,
  'last_location_at': lastLocationAt,
};

class _Fake implements CouriersRepo {
  _Fake(this.couriers);
  final List<Map<String, dynamic>> couriers;

  @override
  Future<dynamic> list() async => {'enabled': true, 'couriers': couriers};

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async =>
      {'activation_code': '1'};

  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}

  @override
  Future<String> newCode(String id) async => '654321';

  @override
  Future<Map<String, dynamic>> revokeSessions(String id) async =>
      {'courier': {'id': id, 'app_code_version': 2}};

  @override
  Future<void> setSystemEnabled(bool enabled) async {}

  @override

  Future<void> saveDocument(String id, Map<String, dynamic> body) async {}


  @override

  Future<void> removeDocument(String id, String type) async {}


  @override
  void clearCache() {}
}

void main() {
  group('قاعدة الـ١٠ دقايق', () {
    test('موقع أقدم من ١٠ دقايق قديم، وأحدث منها حديث، ومفيش موقع = قديم', () {
      expect(
        isLocationStale(_ago(const Duration(minutes: 11)), now: _now),
        isTrue,
      );
      expect(
        isLocationStale(_ago(const Duration(minutes: 9)), now: _now),
        isFalse,
      );
      expect(isLocationStale(null, now: _now), isTrue);
      expect(isLocationStale('', now: _now), isTrue);
      expect(isLocationStale('مش تاريخ', now: _now), isTrue);
    });

    test('isDispatchable: لازم مفعّل + متاح + موقع حديث', () {
      final fresh = _ago(const Duration(minutes: 2));
      final old = _ago(const Duration(days: 1));
      expect(isDispatchable(_courier(lastLocationAt: fresh), now: _now), isTrue);
      expect(isDispatchable(_courier(lastLocationAt: old), now: _now), isFalse);
      expect(
        isDispatchable(_courier(available: false, lastLocationAt: fresh), now: _now),
        isFalse,
      );
      expect(
        isDispatchable(_courier(active: false, lastLocationAt: fresh), now: _now),
        isFalse,
      );
      expect(isDispatchable(_courier(), now: _now), isFalse);
    });
  });

  group('سطر قائمة الإسناد', () {
    test('متاح بموقع قديم بيتكتب «متاح — موقعه قديم» مع عمر الموقع', () {
      final line = courierPickerLabel(
        _courier(lastLocationAt: _ago(const Duration(days: 1, hours: 6))),
        now: _now,
      );
      expect(line, contains(kAvailableStaleLocation));
      expect(line, contains('آخر موقع قبل 1 يوم'));
      expect(line, contains('#1'));
    });

    test('متاح بموقع حديث بيفضل «متاح»', () {
      final line = courierPickerLabel(
        _courier(lastLocationAt: _ago(const Duration(minutes: 2))),
        now: _now,
      );
      expect(line, contains(kAvailable));
      expect(line, isNot(contains(kAvailableStaleLocation)));
    });

    test('مشغول بطلب أو مش متاح مالهمش علاقة بالموقع', () {
      expect(
        courierPickerLabel(
          _courier(currentOrderId: 'o1', lastLocationAt: _ago(const Duration(days: 2))),
          now: _now,
        ),
        contains(kBusyWithOrder),
      );
      expect(
        courierPickerLabel(
          _courier(available: false, lastLocationAt: _ago(const Duration(minutes: 1))),
          now: _now,
        ),
        contains(kUnavailable),
      );
    });
  });

  testWidgets('شاشة المناديب بتعلّم اللي موقعه قديم كإنه مش متاح', (tester) async {
    final repo = _Fake([
      _courier(
        lastLocationAt: DateTime.now()
            .subtract(const Duration(days: 2))
            .toUtc()
            .toIso8601String(),
      ),
      {
        ..._courier(
          lastLocationAt: DateTime.now()
              .subtract(const Duration(minutes: 2))
              .toUtc()
              .toIso8601String(),
        ),
        'id': 'c2',
        'courier_number': 3,
        'name': 'سيد كامل',
      },
    ]);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CouriersPage(repo: repo))),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(kAvailableStaleLocation), findsOneWidget);
    expect(find.text(kAvailable), findsOneWidget);
    expect(find.text(kUnavailable), findsNothing);
  });
}
