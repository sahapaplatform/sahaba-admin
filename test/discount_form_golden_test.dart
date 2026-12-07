import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/discounts/domain/discounts_repo.dart';
import 'package:sahaba_admin/features/discounts/presentation/discounts_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements DiscountsRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'name': 'مطعم النخيل', 'short_no': 12},
      ];

  @override
  Future<List<Map<String, dynamic>>> list() async => [];

  @override
  Future<List<Map<String, dynamic>>> items(String restaurantId) async => [
        {'id': 'i1', 'name': 'برجر لحم'},
        {'id': 'i2', 'name': 'بيتزا مارجريتا'},
      ];

  @override
  Future<void> create(Map<String, dynamic> body) async {}
  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}
  @override
  Future<void> remove(String id) async {}
  @override
  void clearCache() {}
}

void main() {
  testWidgets('حوار الخصم — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 1000));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: DiscountsPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(FilledButton, kAuditEntityDiscount));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/discount_form.png'));
  });
}
