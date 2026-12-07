import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/plans/domain/plans_repo.dart';
import 'package:sahaba_admin/features/plans/presentation/plans_page.dart';
import 'orders_dialogs_fakes.dart';
import 'test_fonts.dart';

class FakePlansRepo implements PlansRepo {
  int cleared = 0;
  int loads = 0;
  @override
  Future<List<Map<String, dynamic>>> plans() async {
    loads++;
    return kPlansSample.map((e) => {...e}).toList();
  }

  @override
  void clearCache() => cleared++;
}

void main() {
  testWidgets('شاشة الباقات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: PlansPage(repo: FakePlansRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/plans_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
