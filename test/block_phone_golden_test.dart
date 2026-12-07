import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/domain/block_phone_repo.dart';
import 'package:sahaba_admin/features/orders/presentation/block_phone_button.dart';

class _FakeRepo implements BlockPhoneRepo {
  @override
  Future<List<Map<String, dynamic>>> blocked(String restaurantId) async => [];
  @override
  Future<void> block(String restaurantId, String phone) async {}
  @override
  Future<void> unblock(String blockId) async {}
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('زرار حجب الرقم — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(700, 300));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: BlockPhoneButton(restaurantId: 'r1', phone: '01000000000', repo: _FakeRepo()),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/block_phone.png'));
  });
}
