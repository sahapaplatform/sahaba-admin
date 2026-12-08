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
  testWidgets('شاشة واحدة: المحافظات ومعاها أحياؤها وحالتهم', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    expect(find.text('الإسكندرية'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('سموحة'), findsOneWidget);
    expect(find.text('سيدي بشر'), findsOneWidget);
    expect(find.textContaining('3 $kZoneCorners'), findsOneWidget);
    // مفتاحين محافظات + مفتاحين أحياء
    expect(find.byType(Switch), findsNWidgets(4));
    // المحافظة المقفولة بتقولها بصراحة، ومحافظة من غير أحياء ليها رسالة
    expect(find.text(kCoverageGovClosedHint), findsOneWidget);
    expect(find.text(kCoverageNoAreas), findsOneWidget);
    await _end(tester);
  });

  testWidgets('سويتش المحافظة بينادى setGovernorateOpen ويظهر رسالة القفل', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('gov 3 false'));
    expect(find.text(kCoverageGovClosedMsg), findsOneWidget);
    await _end(tester);
  });

  testWidgets('سويتش الحي بينادى setAreaOpen', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    // التانى فى الشجرة هو مفتاح أول حي (سموحة) بعد مفتاح المحافظة.
    await tester.tap(find.byType(Switch).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('area a1 false'));
    expect(find.text(kCoverageAreaClosedMsg), findsOneWidget);
    await _end(tester);
  });

  testWidgets('رسم مضلع الحي: الفورم بيفتح بكورنرات الحي وبيحفظ على نفس الحي', (tester) async {
    HttpOverrides.global = FakeOfflineHttpOverrides();
    stubPathProvider();
    final repo = FakeZonesRepo();
    await _open(tester, repo, size: const Size(900, 1400));

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ZoneForm), matching: find.text('3 $kZoneCorners')),
      findsOneWidget,
    );

    final center = tester.getCenter(find.byType(FlutterMap));
    await tester.tapAt(center + const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      find.descendant(of: find.byType(ZoneForm), matching: find.text('4 $kZoneCorners')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'سموحة الجديدة');
    await tester.tap(find.text(kSave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final save = repo.calls.firstWhere((x) => x.startsWith('save'));
    expect(save, startsWith('save a1'));
    expect(save, contains('name_ar: سموحة الجديدة'));
    expect(save, contains('is_open: true'));
    await _end(tester);
  });
}
