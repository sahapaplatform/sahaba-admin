import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/couriers/domain/courier_pay_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/courier_pay_page.dart';

/// كل الأرقام جاية من السيرفر، و`order_fee` دايمًا موجود (0 لو مش متسجل).
class FakeCourierPayRepo implements CourierPayRepo {
  final List<({int? govId, Map<String, String> pay})> saves = [];
  int loads = 0;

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
      rows: <CourierPayRowSnapshot>[
        (
          govId: 1,
          pay: <String, String>{
            'per_km_pickup': '3.5',
            'pickup_fee': '6',
            'per_km_delivery': '4.5',
            'delivery_fee': '8',
            'order_fee': '2.5',
          },
        ),
      ],
      exDef: <String, String>{},
      exRows: <int, Map<String, String>>{},
    );
  }

  @override
  Future<void> save({int? govId, required Map<String, String> pay}) async =>
      saves.add((govId: govId, pay: pay));

  /// استثناءات الحالات غير الناجحة: بتتسجل هنا كمان عشان نتأكد إنها بتوصل للسيرفر.
  final List<({int? govId, Map<String, String> ex})> exSaves = [];

  @override
  Future<void> saveException({int? govId, required Map<String, String> ex}) async =>
      exSaves.add((govId: govId, ex: ex));

  @override
  Future<void> remove(int govId) async {}

  @override
  void clearCache() {}
}

Future<FakeCourierPayRepo> _pump(WidgetTester tester) async {
  final repo = FakeCourierPayRepo();
  await tester.binding.setSurfaceSize(const Size(760, 1400));
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: CourierPayPage(repo: repo)),
  ));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  return repo;
}

/// الـtoast بيسبّب timer مفتوح بعد نهاية الاختبار.
Future<void> _drain(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  testWidgets('سعر الأوردر: خانة خامسة في كل صف، والقيمة الجاية من السيرفر بتظهر', (tester) async {
    await _pump(tester);
    // صف افتراضي + صف محافظة = خانتين لسعر الأوردر.
    expect(find.text(kOrderFee), findsNWidgets(2));
    // ٤ خانات لكل صف أجر — «رسم التوصيل» بقى قراءة بس (شرائح courier_pay)
    // + ٤ خانات لاستثناءات الحالات غير الناجحة في آخر الشاشة.
    expect(find.byType(TextField), findsNWidgets(12));
    final fees = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((f) => f.controller!.text)
        .take(8)
        .toList();
    expect(fees, ['3', '5', '4', '0', '3.5', '6', '4.5', '2.5']);
  });

  testWidgets('سعر الأوردر بيتبعت في الـPUT، والصفر بيتحفظ زي أي رقم', (tester) async {
    final repo = await _pump(tester);
    await tester.tap(find.byType(FilledButton).first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.saves.length, 1);
    expect(repo.saves.single.govId, isNull);
    expect(repo.saves.single.pay, {
      'per_km_pickup': '3',
      'pickup_fee': '5',
      'per_km_delivery': '4',
      'delivery_fee': '7',
      'order_fee': '0',
    });
    await _drain(tester);
  });

  testWidgets('سعر الأوردر المعدّل بيتحفظ، وفاضي بيمنع الحفظ', (tester) async {
    final repo = await _pump(tester);
    // خانة سعر الأوردر بتاعة الصف الافتراضي هى الرابعة.
    await tester.enterText(find.byType(TextField).at(3), '12.5');
    await tester.tap(find.byType(FilledButton).first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.saves.single.pay['order_fee'], '12.5');

    await tester.enterText(find.byType(TextField).at(3), '');
    await tester.tap(find.byType(FilledButton).first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.saves.length, 1);
    expect(find.text(kCourierPayNumbersInvalid), findsOneWidget);
    await _drain(tester);
  });
}
