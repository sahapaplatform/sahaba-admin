import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/orders/domain/courier_box_repo.dart';
import 'package:sahaba_admin/features/orders/presentation/courier_box.dart';

/// مستودع وهمى: طلب توصيل سحابة من غير مندوب، وفيه ٣ مناديب مفعّلين.
class _FakeRepo implements CourierBoxRepo {
  _FakeRepo({this.assignFails = false});

  final bool assignFails;
  int assignCalls = 0;

  @override
  Future<dynamic> info(String orderId) async => {
        'by_sahaba': true,
        'can_change': true,
        'can_reissue_codes': false,
        'courier': null,
        'offer': null,
      };

  @override
  Future<List<Map<String, dynamic>>> couriers() async => [
        {'id': 'a', 'is_active': true, 'courier_number': 1, 'name': 'مندوب تجربة (مؤقت)', 'phone': '01000000099'},
        {'id': 'b', 'is_active': true, 'courier_number': 375, 'name': 'مندوب تاني', 'phone': '01000000098'},
        {'id': 'c', 'is_active': true, 'courier_number': 759, 'name': 'مندوب تجربة — GPT', 'phone': '01000000097'},
      ];

  @override
  Future<void> assign(String orderId, String courierId) async {
    assignCalls++;
    if (assignFails) throw Exception('CODE_ALREADY_SET');
  }

  @override
  Future<void> unassign(String orderId) async {}

  @override
  Future<Map<String, dynamic>> reissueCodes(String orderId) async => const {};

  @override
  Future<void> setDeliveryBy(String orderId, String deliveryBy, {String? reason}) async {}

  @override
  void clearCache() {}
}

Future<void> _pumpBox(WidgetTester tester, _FakeRepo repo, {void Function(bool)? onChanged}) async {
  await tester.binding.setSurfaceSize(const Size(900, 900));
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: CourierBox('order-1', 'ready', repo: repo, onCourierChanged: onChanged),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _openPicker(WidgetTester tester) async {
  await tester.tap(find.text(kAssignToCourier));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('قائمة الإسناد فيها حقل بحث بيفلتر بالاسم فورًا', (tester) async {
    await _pumpBox(tester, _FakeRepo());
    await _openPicker(tester);

    expect(find.text(kCourierSearchHint), findsOneWidget);
    expect(find.widgetWithText(FilledButton, kAssignShort), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'GPT');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, kAssignShort), findsOneWidget);
    expect(find.textContaining('GPT'), findsWidgets);
  });

  testWidgets('البحث بالتليفون بيرجّع مندوب واحد', (tester) async {
    await _pumpBox(tester, _FakeRepo());
    await _openPicker(tester);

    await tester.enterText(find.byType(TextField), '01000000098');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, kAssignShort), findsOneWidget);
    expect(find.textContaining('مندوب تاني'), findsWidgets);
  });

  testWidgets('لو البحث مفيش له نتيجة بتظهر رسالة واضحة', (tester) async {
    await _pumpBox(tester, _FakeRepo());
    await _openPicker(tester);

    await tester.enterText(find.byType(TextField), 'مفيش حد كده');
    await tester.pumpAndSettle();
    expect(find.text(kCourierSearchEmpty), findsOneWidget);
    expect(find.widgetWithText(FilledButton, kAssignShort), findsNothing);
  });

  testWidgets('بعد الإسناد الناجح الويدجت بيقول للأب إن الطلب بقى عليه مندوب', (tester) async {
    final calls = <bool>[];
    await _pumpBox(tester, _FakeRepo(), onChanged: calls.add);
    await _openPicker(tester);

    await tester.tap(find.widgetWithText(FilledButton, kAssignShort).first);
    await tester.pumpAndSettle();
    // التوست بيفضل شغال ٣.٥ ثانية — بنستناه يخلص عشان ميسيبش timer معلّق.
    await tester.pump(const Duration(seconds: 4));
    expect(calls, [true]);
  });

  testWidgets('لو الإسناد فشل مفيش نداء للأب', (tester) async {
    final calls = <bool>[];
    await _pumpBox(tester, _FakeRepo(assignFails: true), onChanged: calls.add);
    await _openPicker(tester);

    await tester.tap(find.widgetWithText(FilledButton, kAssignShort).first);
    await tester.pumpAndSettle();
    // التوست بيفضل شغال ٣.٥ ثانية — بنستناه يخلص عشان ميسيبش timer معلّق.
    await tester.pump(const Duration(seconds: 4));
    expect(calls, isEmpty);
  });
}
