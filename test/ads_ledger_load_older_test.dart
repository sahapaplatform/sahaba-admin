import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/ads/data/ads_api.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/state/ads_cubit.dart';

class _Repo implements AdsRepo {
  final befores = <String?>[];
  bool failOlder = false;

  @override
  Future<List<Map<String, dynamic>>> stores() async => const [];

  @override
  Future<List<Map<String, dynamic>>> categories() async => const [];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async => const [];

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({
    String? campaignId,
  }) async => (entries: <Map<String, dynamic>>[], balance: 0);

  @override
  Future<AdsLedgerPageData> ledgerPage({
    String? campaignId,
    int limit = 500,
    String? before,
  }) async {
    befores.add(before);
    if (before != null && failOlder) throw Exception('x');
    if (before == null) {
      return const AdsLedgerPageData(
        [
          {'id': 'l1', 'kind': 'fund', 'amount': 450},
        ],
        balance: 300,
        total: 2,
        nextCursor: '2026-12-08T10:00:00.000Z|l1',
      );
    }
    return const AdsLedgerPageData(
      [
        {'id': 'l2', 'kind': 'refund', 'amount': 150},
      ],
      balance: 300,
      total: 2,
    );
  }

  @override
  Future<Map<String, dynamic>> config() async => const {};

  @override
  Future<void> createCampaign({
    required String restaurantId,
    required String? categoryId,
    required int days,
  }) async {}

  @override
  Future<void> fund({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) async {}

  @override
  Future<void> refund({
    required String campaignId,
    required num amount,
    required String ref,
    required String reason,
  }) async {}
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('دفتر الإعلانات: «حمّل الأقدم» بيبعت before من next_cursor ويضيف القيود', () async {
    final r = _Repo();
    final c = AdsCubit(repo: r);
    await c.state.ledger;
    await _settle();
    expect(c.state.ledgerHasMore, isTrue);
    await c.loadLedgerOlder();
    expect(r.befores, [null, '2026-12-08T10:00:00.000Z|l1']);
    expect(c.state.ledgerOlder.map((e) => e['id']), ['l2']);
    expect(c.state.ledgerHasMore, isFalse);
    await c.close();
  });

  test('فشل تحميل أقدم قيود: اللي معروض يفضل وledgerMoreError بيتفعّل', () async {
    final r = _Repo()..failOlder = true;
    final c = AdsCubit(repo: r);
    await c.state.ledger;
    await _settle();
    await c.loadLedgerOlder();
    expect(c.state.ledgerOlder, isEmpty);
    expect(c.state.ledgerMoreError, isTrue);
    expect(c.state.ledgerLoadingMore, isFalse);
    await c.close();
  });
}
