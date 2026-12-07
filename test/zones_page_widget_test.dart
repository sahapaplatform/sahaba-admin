import 'dart:io';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/zones/presentation/zone_form.dart';
import 'package:sahaba_admin/features/zones/presentation/zones_page.dart';

import 'fake_http.dart';
import 'zones_fakes.dart';

Widget _app(FakeZonesRepo repo) => MaterialApp(
  theme: ThemeData(fontFamily: 'Cairo'),
  home: Scaffold(body: ZonesPage(repo: repo)),
);

Future<void> _open(WidgetTester tester, FakeZonesRepo repo, {Size size = const Size(900, 800)}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(_app(repo));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// بيقفل الاختبار نضيف: بيخلّص تايمر الـSnackBar وبعدها بيشيل الشجرة
/// (من غير كده الـbinding بيشتكى من animation شغالة بعد dispose).
Future<void> _end(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  testWidgets('القايمة بترسم المنطقتين بعدد الكورنرز وحالتهم', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    expect(find.text('الإسكندرية'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.textContaining('3 $kZoneCorners'), findsOneWidget);
    expect(find.textContaining('4 $kZoneCorners'), findsOneWidget);
    expect(find.textContaining(kZoneOpenLabel), findsOneWidget);
    expect(find.textContaining(kZoneClosedLabel), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(2));
    await _end(tester);
  });

  testWidgets('السويتش بينادى setOpen على الـrepo وبيظهر رسالة القفل', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('setOpen z1 false'));
    expect(find.text(kZoneClosedMsg), findsOneWidget);
    await _end(tester);
  });

  testWidgets('المسح: الحوار بيأكد والـrepo بيتمسح منه', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining(kZoneDelete), findsWidgets);

    await tester.tap(find.text(kDeleteIt));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('remove z1'));
    expect(find.text(kZoneDeleted), findsOneWidget);
    await _end(tester);
  });

  testWidgets('المسح: إلغاء الحوار مابيمسحش', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(kAuditActionCancel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls.where((x) => x.startsWith('remove')), isEmpty);
    await _end(tester);
  });

  testWidgets('الفورم: 3 ضغطات على الخريطة بيقفلوا الشكل والحفظ بيبعته', (tester) async {
    HttpOverrides.global = FakeOfflineHttpOverrides();
    stubPathProvider();
    final repo = FakeZonesRepo();
    await _open(tester, repo, size: const Size(900, 1200));

    await tester.tap(find.text(kZoneNew));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ZoneForm), matching: find.text('0 $kZoneCorners')),
      findsOneWidget,
    );

    final center = tester.getCenter(find.byType(FlutterMap));
    for (final d in const [Offset(-60, -60), Offset(60, -60), Offset(0, 60)]) {
      await tester.tapAt(center + d);
      // ١٢٠ مللى بين الضغطات: أقل من نافذة الـdouble-tap، والمفروض برضه تتسجّل
      // كورنرز، لأن الفورم شال doubleTapZoom (كان بيبلع الكورنر التالت).
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(
      find.descendant(of: find.byType(ZoneForm), matching: find.text('3 $kZoneCorners')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'المنصورة');
    await tester.tap(find.text(kSave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final save = repo.calls.firstWhere((x) => x.startsWith('save'));
    expect(save, startsWith('save new'));
    expect(save, contains('name_ar: المنصورة'));
    expect(save, contains('is_open: true'));
    await _end(tester);
  });
}
