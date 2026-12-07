import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/restaurants/presentation/store_codes_actions.dart';

/// شاشة المتجر لازم تعرض كودين بس: كود لوحة التاجر وكود الاستقبال.
/// «كود التطبيق» اتبدل بكود لوحة التاجر في نفس المكان، فمفروض ميبقاش له أي
/// إشارة على الشاشة.
void main() {
  testWidgets('أكواد المتجر: لوحة التاجر + الاستقبال بس، ومن غير كود التطبيق', (tester) async {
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
    expect(find.textContaining(kAppCode), findsNothing);
    expect(find.byType(OutlinedButton), findsNWidgets(2));

    await tester.tap(find.text(kMerchantCode));
    await tester.pump();
    await tester.tap(find.text(kReceptionCode));
    await tester.pump();

    expect(merchantTaps, 1);
    expect(receptionTaps, 1);
  });
}
