import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_pay_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_pay_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements CourierPayRepo {
  int saves = 0;

  @override
  Future<CourierPaySnapshot> load() async => (
        govs: [
          {'id': 1, 'name_ar': 'الإسكندرية'},
          {'id': 2, 'name_ar': 'القاهرة'},
        ],
        def: {'per_km_pickup': '3', 'pickup_fee': '5', 'per_km_delivery': '4', 'delivery_fee': '7'},
        rows: [
          (
            govId: 1,
            pay: {'per_km_pickup': '3.5', 'pickup_fee': '6', 'per_km_delivery': '4.5', 'delivery_fee': '8'},
          ),
        ],
        exDef: {
          'per_km_pickup': '2',
          'pickup_fee': '5',
          'per_km_outbound': '4',
          'per_km_return': '4',
        },
        exRows: {
          2: {'per_km_pickup': '2.5', 'pickup_fee': '6', 'per_km_outbound': '4.5', 'per_km_return': '5'},
        },
      );

  @override
  Future<void> save({int? govId, required Map<String, String> pay}) async => saves++;

  @override
  Future<void> saveException({int? govId, required Map<String, String> ex}) async =>
      saves++;

  @override
  Future<void> remove(int govId) async {}

  @override
  void clearCache() {}
}

void main() {
  testWidgets('أجر المندوب — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(760, 1180));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: CourierPayPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/courier_pay.png'));
  });
}
