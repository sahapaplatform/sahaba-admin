import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_prices_page.dart';

import 'ads_prices_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('أسعار الإعلانات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 760));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: AdsPricesPage(repo: FakeAdsPricesRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ads_prices.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
