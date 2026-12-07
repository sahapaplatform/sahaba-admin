import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_location_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_location.dart';
import 'fake_http.dart';
import 'old_courier_location.dart' show kLocationSample;
import 'test_fonts.dart';

class FakeLocationRepo implements CourierLocationRepo {
  final List<String> calls = [];
  @override
  Future<dynamic> location(String orderId) async {
    calls.add(orderId);
    return kLocationSample;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('لوحة مكان المندوب — الشكل ثابت', (tester) async {
    HttpOverrides.global = FakeOfflineHttpOverrides();
    stubPathProvider();
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(700, 800));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(width: 620, child: CourierLocationPanel('o1', repo: FakeLocationRepo())),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/courier_location.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
