import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/restaurants/presentation/store_codes_actions.dart';

/// شاشة المتجر لازم تعرض كودين بس: كود لوحة التاجر وكود الاستقبال.
/// زرار «كود التطبيق» اتشال لأن مبقاش فيه تطبيق بيستهلكه (السيرفر لسه بيقبل
/// الكود القديم، بس مفيش زرار بيولّد واحد جديد).
void main() {
  testWidgets('أكواد المتجر: لوحة التاجر + الاستقبال موجودين، وكود التطبيق اتشال', (tester) async {
    var merchantTaps = 0;
    var receptionTaps = 0;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StoreCodesActions(
          onMerchantCode: () => merchantTaps++,
          onReceptionCode: () => receptionTaps++,
        ),
      ),
    ));

    expect(find.text(kMerchantCode), findsOneWidget);
    expect(find.text(kReceptionCode), findsOneWidget);
    expect(find.text(kAppCode), findsNothing);
    expect(find.text(kAppCodeRemovedNote), findsOneWidget);

    await tester.tap(find.text(kMerchantCode));
    await tester.pump();
    await tester.tap(find.text(kReceptionCode));
    await tester.pump();

    expect(merchantTaps, 1);
    expect(receptionTaps, 1);
  });

  test('سطر الشيل بيقول للسيرفر بيفضل بيقبل الكود القديم', () {
    expect(kAppCodeRemovedNote, contains(kAppCode));
    expect(kAppCodeRemovedNote, contains('السيرفر'));
  });
}
