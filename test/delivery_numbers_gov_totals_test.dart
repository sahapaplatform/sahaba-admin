// تاب «بالمحافظة» في أرقام التوصيل: المجاميع لازم تكون على كل الأوردرات،
// مش على أول صفحة (كانت ٥٠ صف من ٣٠٨: توصيل ٢٤٧ بدل ٣٦٥٠٫٠٢).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/delivery_numbers/domain/delivery_numbers_repo.dart';
import 'package:sahaba_admin/features/delivery_numbers/presentation/delivery_numbers_page.dart';

/// fake بيقسّم الصفوف على صفحات زي الـAPI: `limit` + `offset` + `total` + `has_more`.
class _PagedRepo extends DeliveryNumbersRepo {
  _PagedRepo(this.rows, {this.pageCap = 2});
  final List<Map<String, dynamic>> rows;

  /// أقصى عدد صفوف بيرجّعه الرد الواحد (عشان الاختبار يمرّ على أكتر من صفحة).
  final int pageCap;
  int calls = 0;

  @override
  Future<DeliveryNumbersData> load({String? governorate, int limit = 50, int offset = 0}) async {
    calls++;
    final size = limit < pageCap ? limit : pageCap;
    final slice = rows.skip(offset).take(size).toList();
    final end = offset + slice.length;
    return DeliveryNumbersData(
      rows: slice,
      total: rows.length,
      hasMore: end < rows.length,
    );
  }

  @override
  Future<DeliveryNumbersData> loadAll({int pageSize = 200, int maxPages = 50}) async {
    final first = await load(limit: pageSize);
    final all = <Map<String, dynamic>>[...first.rows];
    var page = first;
    var n = 0;
    while (all.length < first.total && page.hasMore && n < maxPages) {
      page = await load(limit: pageSize, offset: all.length);
      if (page.rows.isEmpty) break;
      all.addAll(page.rows);
      n++;
    }
    return DeliveryNumbersData(rows: all, total: first.total, hasMore: all.length < first.total);
  }
}

Map<String, dynamic> _row(int n, String gov, num delivery, num service, num pay) => {
      'order_number': n,
      'status': 'delivered',
      'pay_governorate': gov,
      'created_at': '2026-12-07T20:00:00Z',
      'collected_delivery': delivery,
      'collected_service': service,
      'courier_pay': pay,
      'commission': 0,
      'platform_discount': 0,
      'km_missing': false,
      'gov_missing': false,
      'parts': {
        'order_fee': 20,
        'pickup_fee': 5,
        'delivery_fee': delivery,
        'pickup_km': 3,
        'delivery_km': 6,
      },
    };

void main() {
  test('loadAll بيلف على كل الصفحات ويجيب كل الصفوف', () async {
    final repo = _PagedRepo([
      _row(1, 'الإسكندرية', 58, 4.14, 28),
      _row(2, 'الإسكندرية', 58, 4.14, 28),
      _row(3, 'الإسكندرية', 58, 4.14, 28),
      _row(4, 'القاهرة', 58, 4.14, 18),
      _row(5, 'القاهرة', 58, 4.14, 18),
    ], pageCap: 2);

    final all = await repo.loadAll(pageSize: 2);

    expect(all.rows.length, 5);
    expect(all.total, 5);
    expect(all.hasMore, isFalse);
    expect(repo.calls, greaterThanOrEqualTo(3)); // أكتر من نداء = أكتر من صفحة
  });

  testWidgets('تاب «بالمحافظة» بيجمع على كل الصفوف مش على أول صفحة', (tester) async {
    final repo = _PagedRepo([
      _row(1, 'الإسكندرية', 100, 0, 28),
      _row(2, 'الإسكندرية', 100, 0, 28),
      _row(3, 'الإسكندرية', 100, 0, 28),
      _row(4, 'الإسكندرية', 100, 0, 28),
      _row(5, 'الإسكندرية', 100, 0, 28),
    ], pageCap: 2);

    await tester.binding.setSurfaceSize(const Size(1100, 900));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: DeliveryNumbersPage(repo: repo))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // نروح لتاب «بالمحافظة».
    await tester.tap(find.text(kDeliveryNumbersByGov));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // أجر المندوب في الصف المجموع بيبان مجموع (٥ × ٢٨ = ١٤٠) مش «لسه مفيش أجر».
    expect(find.text(kDeliveryNumbersNoPayYet), findsNothing);
    expect(find.text('140 ج.م'), findsWidgets);

    // كل الصفوف الخمسة محسوبين: توصيل ٥٠٠ (مش ٢٠٠ بتاعة أول صفحة).
    expect(find.text('${kDeliveryNumbersGovBasis}: 5 / 5 $kDeliveryNumbersOrders'), findsOneWidget);
    expect(find.text('500 ج.م'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
