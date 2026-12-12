// صور للشل (مطوي/مفتوح، ديسكتوب/موبايل) للمراجعة البصرية.
// مش golden test: بيكتب PNG على /tmp/preview ومايقارنش بأى baseline.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/theme.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/overview/domain/overview_repo.dart';
import 'package:sahaba_admin/features/overview/presentation/overview_page.dart';
import 'package:sahaba_admin/features/shell/presentation/shell_scaffold.dart';
import 'package:sahaba_admin/features/shell/state/nav_counts_cubit.dart';
import 'package:sahaba_admin/features/shell/state/shell_cubit.dart';

import 'ads_requests_fakes.dart';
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

Future<void> _shot(
  WidgetTester tester,
  Size size,
  String name, {
  bool navOpen = true,
  bool openDrawer = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(size);
  // الحالة محفوظة زي ما الأدمن سابها، والكيوبت بيقراها وهو بيتولد.
  Browser.writeLocal('sahaba.nav.open', navOpen ? '1' : '0');
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MultiBlocProvider(
      providers: [
        BlocProvider<ShellCubit>(create: (_) => ShellCubit()),
        BlocProvider<NavCountsCubit>(
          create: (_) => NavCountsCubit(repo: FakeAdsRequestsRepo()),
        ),
      ],
      child: MaterialApp(
        theme: buildTheme(),
        debugShowCheckedModeBanner: false,
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: ShellScaffold(
          page: OverviewPage(goTo: (_) {}, repo: _FakeOverviewRepo()),
          onLogout: () {},
          onOpenMfa: () {},
        ),
      ),
    ),
  ));
  // كذا دورة: الصور (اللوجو) بتتحل بشكل غير متزامن، فلازم تاخد وقتها قبل اللقطة.
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  // وقت حقيقى قصير: فك تشفير اللوجو بيحصل برّه ساعة الاختبار الوهمية.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
  await tester.pump();
  if (openDrawer) {
    await tester.tap(find.byKey(kShellNavToggleKey));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('/tmp/preview')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('صور الشل: مطوي ومفتوح على الديسكتوب والموبايل', (tester) async {
    await loadTestFonts();
    await _shot(tester, const Size(1400, 900), 'shell-desktop-open');
    await _shot(tester, const Size(1400, 900), 'shell-desktop-closed', navOpen: false);
    await _shot(tester, const Size(800, 900), 'shell-tablet-open');
    await _shot(tester, const Size(390, 844), 'shell-mobile-closed');
    await _shot(tester, const Size(390, 844), 'shell-mobile-open', openDrawer: true);
  });
}
