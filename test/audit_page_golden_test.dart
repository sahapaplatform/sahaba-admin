import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/audit/domain/audit_repo.dart';
import 'package:sahaba_admin/features/audit/presentation/audit_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements AuditRepo {
  @override
  Future<AuditPageData> logsPage({String? before}) async => AuditPageData(await logs());

  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [
        {'id': 'r1', 'name': 'مطعم النخيل', 'short_no': 12},
      ];

  @override
  Future<List<Map<String, dynamic>>> logs({String? restaurantId}) async => [
        {
          'action': 'restaurants_created',
          'created_at': '2026-12-06T10:15:00Z',
          'actor_type': 'platform_admin',
          'restaurant_id': 'r1',
        },
        {
          'action': 'discounts_updated',
          'created_at': '2026-12-06T11:20:00Z',
          'actor_type': 'restaurant_app',
          'restaurant_id': 'r1',
        },
        {
          'action': 'orders_cancelled',
          'created_at': '2026-12-06T12:05:00Z',
          'actor_type': 'system',
          'restaurant_id': null,
        },
      ];

  @override
  void clearCache() {}
}

void main() {
  testWidgets('سجل العمليات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(820, 480));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: AuditPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/audit_page.png'));
  });
}
