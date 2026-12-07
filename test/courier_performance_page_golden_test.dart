import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_performance_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_performance_page.dart';
import 'old_courier_performance_page.dart' show kPerfSample;
import 'test_fonts.dart';

class FakePerformanceRepo implements CourierPerformanceRepo {
  final List<String> calls = [];
  @override
  Future<dynamic> performance({required String from, required String to}) async {
    calls.add('$from..$to');
    return {'couriers': kPerfSample};
  }
}

void main() {
  testWidgets('شاشة أداء المناديب — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: CourierPerformancePage(repo: FakePerformanceRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/courier_performance_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
