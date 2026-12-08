import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/refunds_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/refunds_page.dart';
import 'test_fonts.dart';

const _rows = <Map<String, dynamic>>[
  {'id': 'f1', 'order_number': 1042, 'amount': 275.5, 'status': 'succeeded', 'attempts': 1},
  {'id': 'f2', 'order_number': 1043, 'amount': 90, 'status': 'failed', 'attempts': 3, 'error': 'card_declined'},
  {'id': 'f3', 'order_number': 1044, 'amount': 120, 'status': 'pending', 'attempts': 0},
];

class _FakeRepo implements RefundsRepo {
  @override
  Future<List<Map<String, dynamic>>> list() async => (await page()).rows;

  @override
  Future<RefundsPageData> page({int limit = 100, String? before}) async =>
      const RefundsPageData(_rows);

  @override
  Future<void> retry(String id) async {}

  @override
  void clearCache() {}
}

void main() {
  testWidgets('شاشة الاستردادات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(820, 480));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: RefundsPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/refunds_page.png'));
  });
}
