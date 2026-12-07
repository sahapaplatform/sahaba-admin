import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/coupons/domain/coupons_repo.dart';
import 'package:sahaba_admin/features/coupons/presentation/coupons_page.dart';
import 'package:sahaba_admin/features/discounts/domain/discounts_repo.dart';
import 'package:sahaba_admin/features/discounts/presentation/discounts_page.dart';

/// نفس تاريخ الاختبار في offer_state_test: ٧ ديسمبر ٢٠٢٦.
DateTime _clock() => DateTime.utc(2026, 12, 7, 12);

class _Coupons implements CouponsRepo {
  final writes = <String>[];
  @override
  Future<List<Map<String, dynamic>>> list({String? restaurantId}) async => [
        // منتهي: مفعّل في الداتا بس تاريخه خلص
        {
          'id': 'p1',
          'restaurant_id': 'r1',
          'code': 'TESTEXP',
          'discount_type': 'percentage',
          'discount_value': 20,
          'min_order_amount': 150,
          'usage_count': 3,
          'usage_limit': 10,
          'expires_at': '2026-11-29T23:59:00Z',
          'is_active': true,
        },
        // شغال
        {
          'id': 'p2',
          'restaurant_id': 'r1',
          'code': 'RUNNING20',
          'discount_type': 'percentage',
          'discount_value': 20,
          'min_order_amount': 150,
          'usage_count': 1,
          'usage_limit': 10,
          'expires_at': '2026-12-31T23:59:00Z',
          'is_active': true,
        },
        // بدون تاريخ انتهاء
        {
          'id': 'p3',
          'restaurant_id': 'r1',
          'code': 'NOEND',
          'discount_type': 'fixed_amount',
          'discount_value': 50,
          'min_order_amount': 200,
          'usage_count': 0,
          'usage_limit': null,
          'expires_at': null,
          'is_active': true,
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 4, 'name': 'برجر هاوس'},
      ];

  @override
  Future<void> create(Map<String, dynamic> body) async => writes.add('create');

  @override
  Future<void> update(String id, Map<String, dynamic> body) async => writes.add('update');

  @override
  Future<void> setActive(String id, bool active) async => writes.add('setActive:$id:$active');

  @override
  Future<void> remove(String id) async => writes.add('remove');

  @override
  void clearCache() {}
}

class _Discounts implements DiscountsRepo {
  final writes = <String>[];
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'name': 'مطعم النخيل', 'short_no': 12},
      ];

  @override
  Future<List<Map<String, dynamic>>> list() async => [
        // منتهي: مفعّل بس تاريخه خلص
        {
          'id': 'd1',
          'restaurant_id': 'r1',
          'title': 'TEST خصم منتهي',
          'discount_type': 'percentage',
          'discount_value': 15,
          'menu_item_ids': '',
          'starts_at': '2026-11-01T00:00:00Z',
          'ends_at': '2026-11-29T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
        },
        // لسه مبدأش
        {
          'id': 'd2',
          'restaurant_id': 'r1',
          'title': 'خصم داخل بعدين',
          'discount_type': 'percentage',
          'discount_value': 10,
          'menu_item_ids': '',
          'starts_at': '2026-12-20T00:00:00Z',
          'ends_at': '2026-12-31T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
        },
        // شغال
        {
          'id': 'd3',
          'restaurant_id': 'r1',
          'title': 'خصم شغال',
          'discount_type': 'percentage',
          'discount_value': 20,
          'menu_item_ids': '',
          'starts_at': '2026-12-01T00:00:00Z',
          'ends_at': '2026-12-31T21:00:00Z',
          'is_active': true,
          'funded_by': 'restaurant',
        },
        // بدون تواريخ
        {
          'id': 'd4',
          'restaurant_id': null,
          'title': 'خصم بدون تواريخ',
          'discount_type': 'fixed_amount',
          'discount_value': 10,
          'menu_item_ids': '',
          'starts_at': null,
          'ends_at': null,
          'is_active': true,
          'funded_by': 'platform',
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> items(String restaurantId) async => [];

  @override
  Future<void> create(Map<String, dynamic> body) async => writes.add('create');

  @override
  Future<void> update(String id, Map<String, dynamic> body) async => writes.add('update');

  @override
  Future<void> remove(String id) async => writes.add('remove');

  @override
  void clearCache() {}
}

Future<void> _pump(WidgetTester tester, Widget page) async {
  await tester.binding.setSurfaceSize(const Size(1100, 700));
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Switch _switchAt(WidgetTester tester, int i) =>
    tester.widget<Switch>(find.byType(Switch).at(i));

void main() {
  testWidgets('الكوبونات: المنتهي يبان منتهي والتوجل مطفى ومقفول', (tester) async {
    final repo = _Coupons();
    await _pump(tester, CouponsPage(repo: repo, clock: _clock));

    expect(find.byType(Switch), findsNWidgets(3));
    // الصف الأول منتهي
    expect(find.text('منتهي'), findsOneWidget);
    expect(_switchAt(tester, 0).value, isFalse);
    expect(_switchAt(tester, 0).onChanged, isNull);
    // الشغال واللي بلا تاريخ: مفتوحين
    expect(_switchAt(tester, 1).value, isTrue);
    expect(_switchAt(tester, 1).onChanged, isNotNull);
    expect(_switchAt(tester, 2).value, isTrue);
    expect(_switchAt(tester, 2).onChanged, isNotNull);
    // العلم المخزّن ما اتغيّرش لوحده
    expect(repo.writes, isEmpty);
  });

  testWidgets('الخصومات: منتهي / لسه مبدأش / شغال / بدون تواريخ', (tester) async {
    final repo = _Discounts();
    await _pump(tester, DiscountsPage(repo: repo, clock: _clock));

    expect(find.byType(Switch), findsNWidgets(4));
    expect(find.text('منتهي'), findsOneWidget);
    expect(find.text('لسه مبدأش'), findsOneWidget);

    expect(_switchAt(tester, 0).value, isFalse); // منتهي
    expect(_switchAt(tester, 0).onChanged, isNull);
    expect(_switchAt(tester, 1).value, isFalse); // لسه مبدأش
    expect(_switchAt(tester, 1).onChanged, isNull);
    expect(_switchAt(tester, 2).value, isTrue); // شغال
    expect(_switchAt(tester, 2).onChanged, isNotNull);
    expect(_switchAt(tester, 3).value, isTrue); // بدون تواريخ
    expect(_switchAt(tester, 3).onChanged, isNotNull);
    expect(repo.writes, isEmpty);
  });
}
