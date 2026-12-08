import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/shell/presentation/shell.dart';

/// «المالية» في القائمة الجانبية قسم فيه ٤ شاشات، والضغط على عنوانه كان
/// بيقفل/يفتح بس من غير أي تنقّل — فوكيل المراجعة ضغطه ٥ مرات والـURL فضل
/// /restaurants وسجّل إن العنصر مش بيفتح حاجة.
void main() {
  test('قسم مقفول: ضغطة واحدة تفتحه وتنقل لأول شاشة جواه', () {
    expect(
      navGroupTap(routeCount: 4, collapsed: true, activeInside: false),
      NavGroupTap.openAndGo,
    );
  });

  test('قسم مفتوح ومش اللي انت جوّاه: الضغطة بتقفله بس', () {
    expect(
      navGroupTap(routeCount: 4, collapsed: false, activeInside: false),
      NavGroupTap.collapse,
    );
  });

  test('قسم فيه شاشة واحدة: العنوان بيروح للشاشة', () {
    expect(
      navGroupTap(routeCount: 1, collapsed: false, activeInside: false),
      NavGroupTap.openAndGo,
    );
  });

  test('القسم اللي انت جوّاه مايتقفلش عليك — الضغطة بتنقلك لأول شاشة فيه', () {
    expect(
      navGroupTap(routeCount: 4, collapsed: false, activeInside: true),
      NavGroupTap.openAndGo,
    );
  });
}
