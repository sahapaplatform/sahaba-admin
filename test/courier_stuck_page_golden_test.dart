import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_stuck_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_stuck_page.dart';
import 'ads_requests_fakes.dart';
import 'old_courier_stuck_page.dart' show kStuckSample;
import 'test_fonts.dart';

class FakeStuckRepo implements CourierStuckRepo {
  final List<String> calls = [];
  List<Map<String, dynamic>> couriers_ = [];
  Object? failWith;

  @override
  Future<dynamic> stuck() async => {'orders': kStuckSample};

  @override
  Future<dynamic> couriers() async => {'couriers': couriers_};

  Future<void> _rec(String c) async {
    calls.add(c);
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> reassign(String orderId, String courierId) => _rec('reassign $orderId $courierId');
  @override
  Future<void> close(String orderId) => _rec('close $orderId');
  @override
  Future<void> failDecision(String orderId, bool approve) => _rec('fail $orderId $approve');
  @override
  Future<void> resetAttempts(String orderId, String purpose) => _rec('reset $orderId $purpose');
}

void main() {
  testWidgets('طلبات محتاجة تدخل — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 800));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      // مفيش طلبات إعلانات: الشكل لازم يفضل زى ما هو بالحرف
      home: Scaffold(
        body: CourierStuckPage(
          repo: FakeStuckRepo(),
          adsRepo: FakeAdsRequestsRepo()..pending_ = [],
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/courier_stuck_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
