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

  // 2026-12-09: ملخص المحافظة — الـAPI لسه مش بيرجّع ملخص، فالشاشة بتحسبه من
  // الأحياء وبتقول إنه محسوب؛ ولو الحقول وصلت من السيرفر بتحسبها هي.
  testWidgets('ملخص المحافظة: عدد الأحياء من غير مضلع والمقفولة والجاهزية', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    // الإسكندرية: حي واحد من غير مضلع (سيدي بشر) وحي مقفول واحد، وفيه حي مفتوح بمضلع.
    expect(find.text('$kCoverageAreasNoPolygon: 1  •  $kCoverageAreasClosed: 1  •  '
        '$kCoverageReadyYes ($kCoverageDerivedNote)'), findsOneWidget);
    // القاهرة مقفولة ومن غير أحياء → مش جاهزة.
    expect(find.text('$kCoverageAreasNoPolygon: 0  •  $kCoverageAreasClosed: 0  •  '
        '$kCoverageReadyNo ($kCoverageDerivedNote)'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('ملخص المحافظة بيفضّل حقول السيرفر لو موجودة (no_polygon / areas_without_polygon)', (tester) async {
    const sample = <Map<String, dynamic>>[
      {
        'governorate_id': 3,
        'governorate_name': 'الإسكندرية',
        'governorate_open': true,
        'stores_visible': 1,
        'stores_total': 2,
        'areas_without_polygon': 7,
        'areas_closed': 4,
        'delivery_ready': false,
        'areas': [
          // polygon فاضي بس السيرفر بيقول no_polygon=false — كلام السيرفر هو اللي يتحسب.
          {'id': 'a1', 'name_ar': 'سموحة', 'is_active': true, 'is_open': true, 'polygon': [], 'no_polygon': false},
        ],
      },
    ];
    final repo = FakeZonesRepo(governorates: sample);
    await _open(tester, repo);

    expect(find.text('$kCoverageAreasNoPolygon: 7  •  $kCoverageAreasClosed: 4  •  $kCoverageReadyNo'),
        findsOneWidget);
    // الحقول كلها موجودة → مفيش «محسوبة من الأحياء»، ومفيش تحذير مضلع على الحي.
    expect(find.textContaining(kCoverageDerivedNote), findsNothing);
    expect(find.text(kCoverageNoPolygon), findsNothing);
    await _end(tester);
  });

  // 2026-12-09: الحي اللي من غير مضلع مش بيدخل التغطية أصلًا، فالشاشة لازم تقولها
  // صريح بدل ما «0 كورنر» تعدي كأنها معلومة عادية.
  testWidgets('الحي من غير مضلع عليه تحذير واضح في القايمة', (tester) async {
    final repo = FakeZonesRepo();
    await _open(tester, repo);

    // «سيدي بشر» في الفيك من غير مضلع، و«سموحة» ليها ٣ كورنر.
    expect(find.text(kCoverageNoPolygon), findsOneWidget);
    await _end(tester);
  });

  testWidgets('فورم الحي من غير كورنرات بيحذّر قبل الحفظ', (tester) async {
    HttpOverrides.global = FakeOfflineHttpOverrides();
    stubPathProvider();
    final repo = FakeZonesRepo();
    await _open(tester, repo, size: const Size(900, 1400));

    // تانى زرار تعديل = «سيدي بشر» (من غير مضلع).
    await tester.tap(find.byIcon(Icons.edit_outlined).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.descendant(of: find.byType(ZoneForm), matching: find.text(kZoneNoPolygonWarn)),
      findsOneWidget,
    );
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

  // 2026-12-09: المحافظة المقفولة بتقفل العرض على أحيائها كمان — الحالة الداخلية
  // بتفضل محفوظة، بس المفتاح بيبان باهت ومش بيتضغط، والحي المقفول عليه «استلام بس».
  testWidgets('محافظة مقفولة: مفاتيح أحيائها مش قابلة للضغط والحي المقفول عليه شارة استلام بس', (tester) async {
    const sample = <Map<String, dynamic>>[
      {
        'governorate_id': 9,
        'governorate_name': 'الجيزة',
        'governorate_open': false,
        'stores_visible': 0,
        'stores_total': 2,
        'areas': [
          {'id': 'z1', 'name_ar': 'الدقي', 'is_active': true, 'is_open': true, 'polygon': []},
          {'id': 'z2', 'name_ar': 'المهندسين', 'is_active': true, 'is_open': false, 'polygon': []},
        ],
      },
    ];
    final repo = FakeZonesRepo(governorates: sample);
    await _open(tester, repo);

    // الحي المفتوح جوه محافظة مقفولة بيتكتب عليه إنه مقفول مع المحافظة،
    // والحي المقفول عليه «استلام بس». بنفلتر على نصوص الصفوف نفسها لأن سطر
    // الشرح فوق الصفحة فيه «استلام بس» كمان.
    final rowTexts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((s) => s.contains(kCoverageAreaGovClosed))
        .toList();
    expect(rowTexts.length, 2);
    expect(rowTexts.where((s) => s.contains(kCoveragePickupOnly)).length, 1);

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.length, 3);
    expect(switches[0].onChanged, isNotNull);
    expect(switches[1].onChanged, isNull);
    expect(switches[2].onChanged, isNull);

    // الضغط على مفتاح الحي مش بيوصل للريبو.
    await tester.tap(find.byType(Switch).at(1), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 200));
    expect(repo.calls.where((c) => c.startsWith('area')), isEmpty);
    await _end(tester);
  });
}
