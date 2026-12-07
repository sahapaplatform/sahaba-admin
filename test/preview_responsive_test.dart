// توليد صور للشاشات على ٣ مقاسات (موبايل/تابلت/ديسكتوب) للمراجعة البصرية.
// مش golden test: بيكتب PNG على /tmp/preview ومايقارنش بأى baseline.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/theme.dart';
import 'package:sahaba_admin/features/overview/domain/overview_repo.dart';
import 'package:sahaba_admin/features/overview/presentation/overview_page.dart';

import 'old_overview_page.dart' show kOvRestaurants, kOvOrders, kOvSubs, kOvCounts;
import 'test_fonts.dart';

class _FakeOverviewRepo implements OverviewRepo {
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => kOvRestaurants;
  @override
  Future<List<Map<String, dynamic>>> latestOrders() async => kOvOrders;
  @override
  Future<List<Map<String, dynamic>>> subscriptions() async => kOvSubs;
  @override
  Future<Map<String, dynamic>> counts() async => kOvCounts;
  @override
  void clearCache() {}
}

Future<void> _shot(WidgetTester tester, Size size, String name) async {
  // لازم الاتنين: surfaceSize للرسم، وview.physicalSize عشان MediaQuery
  // (اللى الشاشات بتقرا منه المقاس) يشوف نفس المقاس. من غير التانى الصورة
  // بتطلع بتخطيط ٨٠٠ بكسل جوّه كادر ٣٩٠، وده مش اللى المستخدم بيشوفه.
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(size);
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MaterialApp(
      theme: buildTheme(),
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(body: OverviewPage(goTo: (_) {}, repo: _FakeOverviewRepo())),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  // runAsync: toImage/toByteData بيحتاجوا async حقيقى جوه بيئة الاختبار.
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('/tmp/preview')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('صور الشاشة على ٣ مقاسات', (tester) async {
    await loadTestFonts();
    await _shot(tester, const Size(390, 844), 'overview_mobile');
    await _shot(tester, const Size(834, 900), 'overview_tablet');
    await _shot(tester, const Size(1440, 900), 'overview_desktop');
  });
}
