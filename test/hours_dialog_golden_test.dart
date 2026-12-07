import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/restaurants/presentation/hours_form.dart';

/// حماية انحدار لحوار ساعات العمل: الحوار ده مش قابل للتجربة من الويب
/// (زراره جوه شيت تفاصيل المتجر مش بيستجيب للكليك فى المتصفح السحابى)،
/// فبنقفل شكله بـgolden بدل صورة قبل/بعد من المتصفح.
Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('حوار ساعات العمل — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(900, 1000));
    final r = <String, dynamic>{'id': 'test-id', 'name': 'مطعم تجربة'};
    final hours = <Map<String, dynamic>>[
      for (var d = 0; d < 7; d++)
        {'day_of_week': d, 'is_closed': false, 'opens_at': '10:00', 'closes_at': '23:59'}
    ];
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: Center(child: RestaurantHoursForm(r, hours))),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/hours_dialog.png'));
  });
}
