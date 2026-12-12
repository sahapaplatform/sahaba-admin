import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/restaurants/presentation/store_codes_issue.dart';

void main() {
  // الحقلين من عقد الـAPI (صف 819b): الزرار بيظهر لو أي واحد منهم false.
  test('storeNeedsCodes بيقرا has_merchant_code / has_reception_code', () {
    expect(storeNeedsCodes({'has_merchant_code': false, 'has_reception_code': true}), isTrue);
    expect(storeNeedsCodes({'has_merchant_code': true, 'has_reception_code': false}), isTrue);
    expect(storeNeedsCodes({'has_merchant_code': true, 'has_reception_code': true}), isFalse);
    // الـAPI لسه مش منشور بالحقول: مفيش زرار.
    expect(storeNeedsCodes({'id': 'x'}), isFalse);
  });

  testWidgets('حوار الأكواد بيعرض الكودين مرة واحدة مع تحذير وزرار نسخ لكل واحد', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(
        body: Builder(
          builder: (c) => TextButton(
            onPressed: () => showDialog<void>(
              context: c,
              builder: (_) => const IssuedCodesDialog(
                storeName: 'متجر ١١',
                merchantCode: 'MCH-123456',
                receptionCode: 'MNU-654321',
              ),
            ),
            child: const Text('افتح'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();

    expect(find.text('MCH-123456'), findsOneWidget);
    expect(find.text('MNU-654321'), findsOneWidget);
    expect(find.text(kIssueCodesOnceTip), findsOneWidget);
    expect(find.text(kMerchantCode), findsOneWidget);
    expect(find.text(kReceptionCode), findsOneWidget);
    // زرار نسخ لكل كود + زرار نسخ الاتنين في الفوتر.
    expect(find.byIcon(Icons.copy_all_outlined), findsNWidgets(2));
  });
}
