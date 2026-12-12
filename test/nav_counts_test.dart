import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/shell/state/nav_counts_cubit.dart';

import 'ads_requests_fakes.dart';

class _CountingRepo extends FakeAdsRequestsRepo {
  _CountingRepo(this._counts);
  final List<int> _counts;
  int _i = 0;

  @override
  Future<List<Map<String, dynamic>>> pending() async {
    final n = _counts[_i.clamp(0, _counts.length - 1)];
    if (_i < _counts.length - 1) _i++;
    return List.generate(n, (k) => {'id': 'c$k', 'restaurant_id': 'r$k'});
  }
}

class _FlakyRepo extends FakeAdsRequestsRepo {
  bool fail = false;

  @override
  Future<List<Map<String, dynamic>>> pending() async {
    if (fail) throw Exception('down');
    return [
      {'id': 'c1', 'restaurant_id': 'r1'},
      {'id': 'c2', 'restaurant_id': 'r2'},
    ];
  }
}

void main() {
  test('أول تحميل: بياخد العدد من غير ما ينبّه', () async {
    final cubit = NavCountsCubit(repo: _CountingRepo([2]));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.pendingAds, 2);
    expect(cubit.state.newOnes, 0);
  });

  testWidgets('التأجيل: التحميل بيحصل بعد أول إطار', (tester) async {
    final cubit = NavCountsCubit(repo: _CountingRepo([2]), deferFirstLoad: true);
    expect(cubit.state.pendingAds, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump();
    expect(cubit.state.pendingAds, 2);
  });

  test('لما يوصل طلب جديد: newOnes بيسجّل الفرق', () async {
    final cubit = NavCountsCubit(repo: _CountingRepo([1, 3]));
    await Future<void>.delayed(Duration.zero);
    await cubit.load();
    expect(cubit.state.pendingAds, 3);
    expect(cubit.state.newOnes, 2);
    cubit.acknowledge();
    expect(cubit.state.newOnes, 0);
    // ومش بيرجع ينبّه تانى لو العدد ما زادش
    await cubit.load();
    expect(cubit.state.newOnes, 0);
    expect(cubit.state.pendingAds, 3);
  });

  test('فشل التحميل مش بيصفّر العدّاد', () async {
    final repo = _FlakyRepo();
    final cubit = NavCountsCubit(repo: repo);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.pendingAds, 2);
    repo.fail = true;
    await cubit.load();
    expect(cubit.state.pendingAds, 2);
    expect(cubit.state.newOnes, 0);
  });
}
