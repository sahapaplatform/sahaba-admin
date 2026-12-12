// شاشة أرقام التوصيل: تلات أرقام مستقلة لكل أوردر، وأجزاء أجر المندوب ظاهرة،
// ومفيش أي «صافي» ولا «فرق» في الشاشة.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/delivery_numbers/domain/delivery_numbers_repo.dart';
import 'package:sahaba_admin/features/delivery_numbers/presentation/delivery_numbers_page.dart';

class _FakeRepo extends DeliveryNumbersRepo {
  _FakeRepo(this.rows, {this.dataFixAt});
  final List<Map<String, dynamic>> rows;
  final DateTime? dataFixAt;
  @override
  Future<DeliveryNumbersData> load({String? governorate, int limit = 50, int offset = 0}) async =>
      DeliveryNumbersData(rows: rows, total: rows.length, hasMore: false, dataFixAt: dataFixAt);

  @override
  Future<DeliveryNumbersData> loadAll({int pageSize = 200, int maxPages = 50}) => load();
}

Map<String, dynamic> _row({bool kmMissing = false}) => {
      'order_number': 334,
      'status': 'delivered',
      'pay_governorate': '1',
      'created_at': '2026-12-07T20:00:00Z',
      'collected_delivery': 15,
      'collected_service': 5,
      'courier_pay': 75,
      'commission': 0,
      'platform_discount': 0,
      'km_missing': kmMissing,
      'gov_missing': false,
      'parts': {
        'order_fee': 20,
        'pickup_fee': 5,
        'delivery_fee': 50,
        'pickup_km': 3,
        'delivery_km': 6,
      },
    };

void main() {
  testWidgets('التلات أرقام وأجزاء الأجر ظاهرة، ومفيش صافي', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: DeliveryNumbersPage(repo: _FakeRepo([_row()])))));
    await tester.pumpAndSettle();

    expect(find.text(kDeliveryNumbersCustomerPaid), findsOneWidget);
    expect(find.text(kDeliveryNumbersCourierPay), findsOneWidget);
    expect(find.text(kDeliveryNumbersStoreCharged), findsOneWidget);

    expect(find.text('20 ج.م'), findsOneWidget);
    expect(find.text('5 ج.م'), findsWidgets);
    expect(find.text('50 ج.م'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);

    expect(find.textContaining('صافي'), findsNothing);
    expect(find.textContaining('فرق'), findsNothing);
  });

  testWidgets('الأوردر الأقدم من تصحيح البيانات بيتعلم', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: DeliveryNumbersPage(
                repo: _FakeRepo([_row()], dataFixAt: DateTime.utc(2026, 12, 8))))));
    await tester.pumpAndSettle();
    expect(find.textContaining(kDeliveryNumbersBeforeFix), findsOneWidget);
  });

  testWidgets('الأوردر الجديد من غير علامة', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: DeliveryNumbersPage(
                repo: _FakeRepo([_row()], dataFixAt: DateTime.utc(2026, 12, 1))))));
    await tester.pumpAndSettle();
    expect(find.textContaining(kDeliveryNumbersBeforeFix), findsNothing);
  });

  testWidgets('كيلومترات ناقصة بتتعلم بسببها', (tester) async {
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: DeliveryNumbersPage(repo: _FakeRepo([_row(kmMissing: true)])))));
    await tester.pumpAndSettle();
    expect(find.textContaining(kDeliveryNumbersKmMissing), findsOneWidget);
  });

  testWidgets('الأوردر اللي لسه مش مسلّم بيقول «لسه مفيش أجر» مش صفر', (tester) async {
    final undelivered = _row()
      ..['status'] = 'pending'
      ..['collected_delivery'] = null
      ..['collected_service'] = null
      ..['courier_pay'] = null
      ..['parts'] = {
        'order_fee': null,
        'pickup_fee': null,
        'delivery_fee': null,
        'pickup_km': null,
        'delivery_km': null,
      };
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: DeliveryNumbersPage(repo: _FakeRepo([undelivered])))));
    await tester.pumpAndSettle();
    expect(find.text(kDeliveryNumbersNoPayYet), findsOneWidget);
    expect(find.text(kDeliveryNumbersPartsMissing), findsNothing);
    expect(find.text(kDeliveryNumbersTotal), findsNothing);
  });
}
