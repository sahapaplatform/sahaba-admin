import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/couriers/domain/refunds_repo.dart';
import 'package:sahaba_admin/features/couriers/state/refunds_cubit.dart';

class _Repo implements RefundsRepo {
  final befores = <String?>[];
  bool failOlder = false;

  @override
  Future<List<Map<String, dynamic>>> list() async => (await page()).rows;

  @override
  Future<RefundsPageData> page({int limit = 100, String? before}) async {
    befores.add(before);
    if (before != null && failOlder) throw Exception('x');
    if (before == null) {
      return const RefundsPageData(
        [
          {'id': 'r1', 'status': 'succeeded'},
        ],
        total: 2,
        hasMore: true,
        nextCursor: '2026-12-08T10:00:00.000Z|r1',
      );
    }
    return const RefundsPageData(
      [
        {'id': 'r2', 'status': 'failed'},
      ],
      total: 2,
      hasMore: false,
    );
  }

  @override
  Future<void> retry(String id) async {}

  @override
  void clearCache() {}
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('حمّل الأقدم: بيبعت before من next_cursor ويضيف الصفوف ويقفل الزر لما مفيش أقدم', () async {
    final r = _Repo();
    final c = RefundsCubit(repo: r);
    await c.state.future;
    await _settle();
    expect(c.state.hasMore, isTrue);
    await c.loadOlder();
    expect(r.befores, [null, '2026-12-08T10:00:00.000Z|r1']);
    expect(c.state.older.map((e) => e['id']), ['r2']);
    expect(c.state.hasMore, isFalse);
    await c.close();
  });

  test('فشل حمّل الأقدم: اللي معروض يفضل وmoreError بيتفعّل', () async {
    final r = _Repo()..failOlder = true;
    final c = RefundsCubit(repo: r);
    await c.state.future;
    await _settle();
    await c.loadOlder();
    expect(c.state.older, isEmpty);
    expect(c.state.moreError, isTrue);
    expect(c.state.loadingMore, isFalse);
    await c.close();
  });

  test('load بيصفّر الأقدم والمؤشر', () async {
    final r = _Repo();
    final c = RefundsCubit(repo: r);
    await c.state.future;
    await _settle();
    await c.loadOlder();
    expect(c.state.older, hasLength(1));
    c.load();
    await c.state.future;
    await _settle();
    expect(c.state.older, isEmpty);
    expect(c.state.hasMore, isTrue);
    expect(r.befores, [null, '2026-12-08T10:00:00.000Z|r1', null]);
    await c.close();
  });
}
