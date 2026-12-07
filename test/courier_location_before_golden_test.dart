import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_courier_location.dart';
import 'fake_http.dart';
import 'test_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('لوحة مكان المندوب قبل الـrefactor — للمقارنة', (tester) async {
    HttpOverrides.global = FakeOfflineHttpOverrides();
    stubPathProvider();
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(700, 800));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(width: 620, child: OldCourierLocationPanel('o1')),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_courier_location.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
