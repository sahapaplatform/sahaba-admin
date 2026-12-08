import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/payments/domain/payments_repo.dart';
import 'package:sahaba_admin/features/payments/state/payments_cubit.dart';

class _Repo implements PaymentsRepo {
  final befores = <String?>[];
  final rids = <String?>[];
  bool failOlder = false;

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [];

  @override
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId}) async {
    final p = await paymentsPage(restaurantId: restaurantId);
    return (reviewCount: p.reviewCount, rows: p.rows);
  }

  @override
  Future<PaymentsPageData> paymentsPage({int limit = 100, String? before, String? restaurantId}) async {
    befores.add(before);
    rids.add(restaurantId);
    if (before != null && failOlder) throw Exception('x');
    if (before == null) {
      return const PaymentsPageData([
        {'id': 'p1', 'status': 'paid'},
      ], reviewCount: 7, total: 2, hasMore: true, nextCursor: '2026-12-08T10:00:00.000Z|p1');
    }
    return const PaymentsPageData([
      {'id': 'p2', 'status': 'under_review'},
    ], reviewCount: 7, total: 2, hasMore: false);
  }

  @override
  Future<Map<String, dynamic>> refund(String id, {required String fundedBy}) async => {};

  @override
  void clearCache() {}
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('حمّل الأقدم: بيبعت before من next_cursor ويضيف الصفوف ويقفل الزر لما مفيش أقدم', () async {
    final r = _Repo();
    final c = PaymentsCubit(repo: r);
    await c.state.future;
    await _settle();
    expect(c.state.hasMore, isTrue);
    await c.loadOlder();
    expect(r.befores, [null, '2026-12-08T10:00:00.000Z|p1']);
    expect(c.state.older.map((e) => e['id']), ['p2']);
    expect(c.state.hasMore, isFalse);
    await c.close();
  });

  test('فشل حمّل الأقدم: اللي معروض يفضل وmoreError بيتفعّل', () async {
    final r = _Repo()..failOlder = true;
    final c = PaymentsCubit(repo: r);
    await c.state.future;
    await _settle();
    await c.loadOlder();
    expect(c.state.moreError, isTrue);
    expect(c.state.hasMore, isTrue);
    expect(c.state.older, isEmpty);
    expect(c.state.loadingMore, isFalse);
    await c.close();
  });

  test('تغيير فلتر المتجر بيرجّع للصفحة الأولى وبيمسح الأقدم', () async {
    final r = _Repo();
    final c = PaymentsCubit(repo: r);
    await c.state.future;
    await _settle();
    await c.loadOlder();
    expect(c.state.older, hasLength(1));
    c.setRestaurant('r1');
    await _settle();
    expect(c.state.older, isEmpty);
    expect(r.befores.last, isNull);
    expect(r.rids.last, 'r1');
    await c.close();
  });
}
