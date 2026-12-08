// استثناءات الحالات غير الناجحة: خانات إدخال + حفظ + رفض الأرقام الغلط.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_pay_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_pay_page.dart';

class _FakeRepo implements CourierPayRepo {
  int loads = 0;
  final List<({int? govId, Map<String, String> ex})> exSaves = [];

  @override
  Future<CourierPaySnapshot> load() async {
    loads++;
    return (
      govs: <Map<String, dynamic>>[
        {'id': 1, 'name_ar': 'الإسكندرية'},
      ],
      def: <String, String>{
        'per_km_pickup': '3',
        'pickup_fee': '5',
        'per_km_delivery': '4',
        'delivery_fee': '7',
        'order_fee': '0',
      },
      rows: <CourierPayRowSnapshot>[],
      exDef: <String, String>{
        'per_km_pickup': '2',
        'pickup_fee': '5',
        'per_km_outbound': '6',
        'per_km_return': '7',
      },
      exRows: <int, Map<String, String>>{
        1: {
          'per_km_pickup': '1',
          'pickup_fee': '2',
          'per_km_outbound': '3',
          'per_km_return': '4',
        },
      },
    );
  }

  @override
  Future<void> save({int? govId, required Map<String, String> pay}) async {}

  @override
  Future<void> saveException({int? govId, required Map<String, String> ex}) async =>
      exSaves.add((govId: govId, ex: ex));

  @override
  Future<void> remove(int govId) async {}

  @override
  void clearCache() {}
}

Future<_FakeRepo> _pump(WidgetTester tester) async {
  final repo = _FakeRepo();
  await tester.binding.setSurfaceSize(const Size(900, 2200));
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: CourierPayPage(repo: repo))));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  return repo;
}

Future<void> _drain(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  testWidgets('الاستثناءات ليها خانات إدخال بقيم السيرفر', (tester) async {
    await _pump(tester);
    // ٤ خانات للافتراضي + ٤ للمحافظة اللي ليها استثناء.
    expect(find.text(kCourierPayExceptionPickupKm), findsNWidgets(2));
    expect(find.text(kCourierPayExceptionReturnKm), findsNWidgets(2));
    final vals = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((f) => f.controller!.text)
        .toList();
    expect(vals, containsAll(<String>['2', '5', '6', '7', '1', '2', '3', '4']));
  });

  testWidgets('الحفظ بيبعت الأربع أرقام للافتراضي وبيرجع يحمّل من السيرفر', (tester) async {
    final repo = await _pump(tester);
    // زرار الحفظ جوه كارت الاستثناءات نفسه (الأول = الافتراضي)، مش بترتيب
    // الأزرار على الشاشة.
    await tester.tap(find.descendant(
      of: find.byKey(const Key('courierPayExceptionCard')),
      matching: find.byType(FilledButton),
    ).first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.exSaves.length, 1);
    expect(repo.exSaves.single.govId, isNull);
    expect(repo.exSaves.single.ex, {
      'per_km_pickup': '2',
      'pickup_fee': '5',
      'per_km_outbound': '6',
      'per_km_return': '7',
    });
    expect(repo.loads, greaterThan(1)); // reload بعد الحفظ
    await _drain(tester);
  });

  testWidgets('خانة فاضية بتمنع الحفظ وبتقول السبب', (tester) async {
    final repo = await _pump(tester);
    // أول خانة جوه كارت الاستثناءات (الافتراضي).
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('courierPayExceptionCard')),
        matching: find.byType(TextField),
      ).first,
      '',
    );
    await tester.tap(find.descendant(
      of: find.byKey(const Key('courierPayExceptionCard')),
      matching: find.byType(FilledButton),
    ).first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.exSaves, isEmpty);
    expect(find.text(kCourierPayExceptionNumbersInvalid), findsOneWidget);
    await _drain(tester);
  });
}
