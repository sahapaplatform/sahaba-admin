import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/domain/courier_box_repo.dart';
import 'package:sahaba_admin/features/orders/presentation/courier_box.dart';

/// مستودع وهمى بيرجّع بيانات ثابتة — الويدجت مش بيتكلم مع الشبكة أصلاً.
class _FakeRepo implements CourierBoxRepo {
  @override
  Future<dynamic> info(String orderId) async => {
        'by_sahaba': true,
        'can_change': true,
        'can_reissue_codes': true,
        'courier': {'id': 'c1', 'number': 12, 'name': 'أحمد سامي', 'phone': '01000000000'},
        'offer': null,
      };
  @override
  Future<List<Map<String, dynamic>>> couriers() async => [];
  @override
  Future<void> assign(String orderId, String courierId) async {}
  @override
  Future<void> unassign(String orderId) async {}
  @override
  Future<Map<String, dynamic>> reissueCodes(String orderId) async =>
      {'pickup_code': '1111', 'delivery_code': '2222'};
  @override
  void clearCache() {}
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('صندوق مندوب الطلب — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: CourierBox('order-1', 'delivering', repo: _FakeRepo()),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/courier_box.png'));
  });
}
