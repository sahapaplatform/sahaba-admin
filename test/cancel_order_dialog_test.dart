// حوار إلغاء الطلب: السبب إجبارى، والشكل بيتقارن بجولدن من الرانر.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/theme.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/orders/presentation/cancel_order_dialog.dart';
import 'test_fonts.dart';

Future<BuildContext> _host(WidgetTester tester, {Size size = const Size(700, 560)}) async {
  await loadTestFonts();
  await tester.binding.setSurfaceSize(size);
  late BuildContext ctx;
  // نفس ثيم التطبيق (buildTheme) مش Material الافتراضي، وشيل شريط DEBUG
  // عشان الصورة تبان زي اللي المشرف بيشوفه في اللايف.
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(),
    debugShowCheckedModeBanner: false,
    home: Builder(builder: (c) {
      ctx = c;
      return const Scaffold(body: SizedBox());
    }),
  ));
  await tester.pump();
  return ctx;
}

void main() {
  testWidgets('من غير سبب مفيش إلغاء — رسالة و الحوار بيفضل مفتوح', (tester) async {
    final ctx = await _host(tester);
    String? result;
    showCancelOrderDialog(ctx).then((v) => result = v);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.widgetWithText(FilledButton, kCancelOrder));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(kCancelReasonRequired), findsOneWidget);
    expect(result, isNull);
    expect(find.text(kCancelNoRefundNote), findsOneWidget);
    // قفل الحوار و تنضيف المؤقتات قبل نهاية التست.
    await tester.tap(find.widgetWithText(TextButton, kBack));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // سيبة الـplatform messages الحقيقية تخلص، بعدين نضّف الفريمات.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('الشكل ثابت', (tester) async {
    final ctx = await _host(tester);
    showCancelOrderDialog(ctx);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cancel_order_dialog.png'));
  });
}
