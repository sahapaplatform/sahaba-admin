import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/billing/domain/billing_statement_repo.dart';
import 'package:sahaba_admin/features/billing/presentation/billing_statement.dart';
import 'old_billing_statement.dart' show kStatementSample;
import 'test_fonts.dart';

const kStatementRestaurant = <String, dynamic>{'restaurant_id': 'r1', 'name': 'مطعم النخيل'};

class FakeStatementRepo implements BillingStatementRepo {
  final List<String> calls = [];
  Object? failWith;
  @override
  Future<Map<String, dynamic>> statement(String restaurantId) async {
    calls.add('statement $restaurantId');
    return Map<String, dynamic>.from(kStatementSample);
  }

  @override
  Future<void> record({
    required bool settle,
    required String restaurantId,
    required num amount,
    required String note,
  }) async {
    calls.add('${settle ? 'settle' : 'adjust'} $restaurantId $amount $note');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> settle({
    required String entryId,
    required String method,
    required String reference,
    String? paidAt,
  }) async {
    calls.add('settle-entry $entryId $method $reference ${paidAt ?? ''}');
    if (failWith != null) throw failWith!;
  }

  @override
  void clearCache() => calls.add('clear');
}

void main() {
  testWidgets('كشف حساب المتجر — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: BillingStatement(kStatementRestaurant, repo: FakeStatementRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/billing_statement.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
