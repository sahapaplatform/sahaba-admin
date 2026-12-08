import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_ledger_footer.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('العداد ظاهر، والزرار مخفي لما مفيش قيود أقدم', (tester) async {
    await tester.pumpWidget(_wrap(const AdsLedgerFooter(shown: 74, hasMore: false)));
    expect(find.textContaining(kAuditShownRows), findsOneWidget);
    expect(find.text('${kAuditShownRows}74'), findsOneWidget);
    expect(find.text(kAuditLoadOlder), findsNothing);
  });

  testWidgets('الزرار بيظهر لما فيه قيود أقدم', (tester) async {
    await tester.pumpWidget(_wrap(const AdsLedgerFooter(shown: 74, hasMore: true)));
    expect(find.textContaining(kAuditShownRows), findsOneWidget);
    expect(find.text(kAuditLoadOlder), findsOneWidget);
  });

  testWidgets('وقت التحميل بيبان سبينر بدل الزرار', (tester) async {
    await tester.pumpWidget(
      _wrap(const AdsLedgerFooter(shown: 74, hasMore: true, loadingMore: true)),
    );
    expect(find.text(kAuditLoadOlder), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
