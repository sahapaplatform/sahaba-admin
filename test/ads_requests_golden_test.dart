import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_stuck_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_stuck_page.dart';

import 'ads_requests_fakes.dart';
import 'old_courier_stuck_page.dart' show kStuckSample;
import 'test_fonts.dart';

class _StuckRepo implements CourierStuckRepo {
  @override
  Future<dynamic> stuck() async => {'orders': kStuckSample.take(1).toList()};
  @override
  Future<dynamic> couriers() async => {'couriers': []};
  @override
  Future<void> reassign(String orderId, String courierId) async {}
  @override
  Future<void> close(String orderId) async {}
  @override
  Future<void> failDecision(String orderId, bool approve) async {}
  @override
  Future<void> resetAttempts(String orderId, String purpose) async {}
}

void main() {
  testWidgets('طلبات الإعلانات جوه طلبات محتاجة تدخل — الشكل', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 900));
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Cairo'),
        home: Scaffold(
          body: CourierStuckPage(
            repo: _StuckRepo(),
            adsRepo: FakeAdsRequestsRepo(),
            onOpenAds: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/ads_requests_section.png'),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
