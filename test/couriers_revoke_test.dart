import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';
import 'package:sahaba_admin/features/couriers/domain/couriers_repo.dart';
import 'package:sahaba_admin/features/couriers/presentation/couriers_page.dart';

class _Fake implements CouriersRepo {
  _Fake({this.fail = false});

  final bool fail;
  int revoked = 0;

  @override
  Future<dynamic> list() async => {
    'enabled': true,
    'couriers': [
      {
        'id': 'c1',
        'courier_number': 12,
        'name': 'محمود سعيد',
        'phone': '01012345678',
        'is_active': true,
        'delivered_count': 3,
      },
    ],
  };

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async =>
      {'activation_code': '1'};

  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}

  @override
  Future<String> newCode(String id) async => '654321';

  @override
  Future<Map<String, dynamic>> revokeSessions(String id) async {
    revoked++;
    if (fail) throw ApiException('NOT_FOUND', 404);
    return {
      'courier': {'id': id, 'app_code_version': 2},
    };
  }

  @override
  Future<void> setSystemEnabled(bool enabled) async {}

  @override

  Future<void> saveDocument(String id, Map<String, dynamic> body) async {}


  @override

  Future<void> removeDocument(String id, String type) async {}


  @override
  void clearCache() {}
}

void main() {
  testWidgets('«اقفل كل الجلسات»: تأكيد الأول، وبعدين تنفيذ ورسالة نجاح', (
    tester,
  ) async {
    final repo = _Fake();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CouriersPage(repo: repo))),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('محمود سعيد'), findsOneWidget);

    await tester.tap(find.byTooltip(kMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kCourierRevokeSessions));
    await tester.pumpAndSettle();

    // التأكيد مطلوب: مفيش أي نداء للسيرفر قبل الموافقة.
    expect(find.text(kCourierRevokeConfirm), findsOneWidget);
    expect(repo.revoked, 0);

    await tester.tap(find.text(kCourierRevokeSessions).last);
    await tester.pumpAndSettle();

    expect(repo.revoked, 1);
    expect(find.text(kCourierRevokeDone), findsOneWidget);
    expect(find.textContaining('نسخة الكود'), findsNothing);
    // سيب التوست يخلص وقته (3.5 ثانية) قبل نهاية الاختبار.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('«اقفل كل الجلسات»: خطأ السيرفر بيظهر بنصه', (tester) async {
    final repo = _Fake(fail: true);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CouriersPage(repo: repo))),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byTooltip(kMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kCourierRevokeSessions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kCourierRevokeSessions).last);
    await tester.pumpAndSettle();

    expect(repo.revoked, 1);
    expect(find.text(ApiException('NOT_FOUND', 404).message), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
