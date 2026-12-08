import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/orders/domain/orders_repo.dart';
import 'package:sahaba_admin/features/orders/state/orders_cubit.dart';

class _FakeRepo implements OrdersRepo {
  _FakeRepo({this.failCancel = false});
  final bool failCancel;
  final queries = <({int limit, String? rid, String? status})>[];
  final befores = <String?>[];
  final cancelled = <({String id, String reason})>[];
  int cleared = 0;
  bool failOlder = false;

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
      ];

  @override
  Future<List<Map<String, dynamic>>> orders({required int limit, String? restaurantId, String? status}) async {
    queries.add((limit: limit, rid: restaurantId, status: status));
    return [
      {'id': 'o1', 'order_number': 1, 'status': status ?? 'pending', 'restaurant_id': restaurantId ?? 'r1'},
    ];
  }

  @override
  Future<OrdersPageData> ordersPage({
    required int limit,
    String? before,
    String? restaurantId,
    String? status,
  }) async {
    queries.add((limit: limit, rid: restaurantId, status: status));
    befores.add(before);
    if (before != null && failOlder) throw ApiException('HTTP_500', 500);
    if (before == null) {
      return OrdersPageData(
        [
          {'id': 'o1', 'order_number': 1, 'status': status ?? 'pending', 'restaurant_id': restaurantId ?? 'r1'},
        ],
        hasMore: true,
        nextCursor: '2026-12-08T10:00:00.000Z|o1',
        total: 2,
      );
    }
    return OrdersPageData(
      [
        {'id': 'o2', 'order_number': 2, 'status': 'pending', 'restaurant_id': 'r1'},
      ],
      hasMore: false,
      nextCursor: null,
      total: 2,
    );
  }

  @override
  void clearCache() => cleared++;

  @override
  Future<void> setOrderStatus(String id, String status, {String? reason}) async {
    if (failCancel) throw ApiException('INVALID_STATUS_TRANSITION', 409);
    cancelled.add((id: id, reason: reason ?? ''));
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('الفتح: بيحمّل ٥٠ طلب من غير فلتر', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    expect(repo.queries.single.limit, 50);
    expect(repo.queries.single.rid, isNull);
    expect(repo.queries.single.status, isNull);
    expect(c.state.restaurants.length, 1);
    expect(c.state.hasMore, isTrue);
  });

  test('فلتر المتجر والحالة بيتبعتوا للـAPI', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    c.setRestaurant('r1');
    await _settle();
    c.setStatus('pending');
    await _settle();
    expect(repo.queries.last.rid, 'r1');
    expect(repo.queries.last.status, 'pending');
    c.setStatus(null);
    await _settle();
    expect(repo.queries.last.status, isNull);
    expect(c.state.status, isNull);
  });

  test('«حمّل الأقدم»: بيبعت before من next_cursor ويضيف الصفوف ويقفل الزر لما مفيش أقدم', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    expect(c.state.hasMore, isTrue);
    await c.loadOlder();
    expect(repo.befores, [null, '2026-12-08T10:00:00.000Z|o1']);
    expect(repo.queries.last.limit, 50);
    expect(c.state.older.map((e) => e['id']), ['o2']);
    expect(c.state.hasMore, isFalse);
  });

  test('فشل «حمّل الأقدم»: اللي معروض يفضل وmoreError بيتفعّل', () async {
    final repo = _FakeRepo()..failOlder = true;
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    await c.loadOlder();
    expect(c.state.moreError, isTrue);
    expect(c.state.hasMore, isTrue);
    expect(c.state.older, isEmpty);
    expect(c.state.loadingMore, isFalse);
  });

  test('تغيير الفلتر بيرجّع للصفحة الأولى وبيمسح الأقدم', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    await c.loadOlder();
    expect(c.state.older, hasLength(1));
    c.setRestaurant('r1');
    await _settle();
    expect(c.state.older, isEmpty);
    expect(repo.befores.last, isNull);
  });

  test('التحديث الصامت بيسيب نفس الطلبات من غير لودر', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    c.silentLoad();
    await _settle();
    expect(repo.queries.length, 2);
    expect(await c.state.future!, hasLength(1));
  });

  test('إلغاء الطلب بسبب بيرجع kOrderCancelled وبيرجع يحمّل', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    final res = await c.cancelOrder('o1', 'العميل مش بيرد');
    expect(res, (kOrderCancelled, false));
    expect(repo.cancelled.single.reason, 'العميل مش بيرد');
    expect(repo.queries.length, 2);
  });

  test('إلغاء مرفوض بيرجع رسالة الخطأ', () async {
    final repo = _FakeRepo(failCancel: true);
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    final res = await c.cancelOrder('o1', '');
    expect(res.$2, isTrue);
    expect(res.$1, contains('حالة الطلب'));
  });

  test('Pull-to-refresh بيمسح الكاش', () async {
    final repo = _FakeRepo();
    final c = OrdersCubit(repo: repo, autoRefresh: false);
    await _settle();
    await c.reload();
    expect(repo.cleared, 1);
  });
}
