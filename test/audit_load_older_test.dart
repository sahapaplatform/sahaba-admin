import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/audit/domain/audit_repo.dart';
import 'package:sahaba_admin/features/audit/state/audit_cubit.dart';

class _Repo implements AuditRepo {
  final befores = <String?>[];
  bool fail = false;
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [];
  @override
  Future<List<Map<String, dynamic>>> logs({String? restaurantId}) async => [];
  @override
  void clearCache() {}
  @override
  Future<AuditPageData> logsPage({String? before}) async {
    befores.add(before);
    if (before != null && fail) throw Exception('x');
    if (before == null) {
      return const AuditPageData([{'id': 'a', 'restaurant_id': null}], hasMore: true, nextCursor: 't1|a');
    }
    return const AuditPageData([{'id': 'b', 'restaurant_id': null}], hasMore: false, nextCursor: 't0|b');
  }
}

void main() {
  test('حمّل الأقدم: بيبعت before من next_cursor ويضيف الصفوف ويقفل الزر لما has_more=false', () async {
    final r = _Repo();
    final c = AuditCubit(repo: r);
    await c.state.future;
    await Future<void>.delayed(Duration.zero);
    expect(c.state.hasMore, isTrue);
    await c.loadOlder();
    expect(r.befores, [null, 't1|a']);
    expect(c.state.older.map((e) => e['id']), ['b']);
    expect(c.state.hasMore, isFalse);
    await c.close();
  });

  test('فشل حمّل الأقدم: الصفوف اللي ظاهرة تفضل وmoreError بيتفعّل', () async {
    final r = _Repo()..fail = true;
    final c = AuditCubit(repo: r);
    await c.state.future;
    await Future<void>.delayed(Duration.zero);
    await c.loadOlder();
    expect(c.state.moreError, isTrue);
    expect(c.state.hasMore, isTrue);
    expect(c.state.older, isEmpty);
    await c.close();
  });
}
