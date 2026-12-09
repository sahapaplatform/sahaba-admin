import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/theme.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/shell/presentation/shell_scaffold.dart';
import 'package:sahaba_admin/features/shell/state/nav_counts_cubit.dart';
import 'package:sahaba_admin/features/shell/state/shell_cubit.dart';

import 'ads_requests_fakes.dart';
import 'test_fonts.dart';

/// صفحة وهمية: الهيكل بيتعرض لوحده من غير أي نداء شبكة.
class _FakePage extends StatelessWidget {
  const _FakePage();
  @override
  Widget build(BuildContext context) => const Center(child: Text('صفحة'));
}

Widget _app({ShellCubit? cubit}) => MultiBlocProvider(
  providers: [
    BlocProvider<ShellCubit>(create: (_) => cubit ?? ShellCubit()),
    BlocProvider<NavCountsCubit>(
      create: (_) => NavCountsCubit(repo: FakeAdsRequestsRepo()),
    ),
  ],
  child: MaterialApp(
    theme: buildTheme(),
    debugShowCheckedModeBanner: false,
    builder: (c, child) =>
        Directionality(textDirection: TextDirection.rtl, child: child!),
    home: ShellScaffold(
      page: const _FakePage(),
      onLogout: () {},
      onOpenMfa: () {},
    ),
  ),
);

Future<void> _size(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(size);
}

void main() {
  // الخطوط بتتحمّل مرة واحدة قبل كل الاختبارات: تحميلها جوه testWidgets
  // بيسيب إشعار تغيير خطوط معلّق بعد ما الشجرة تتقفل.
  setUpAll(loadTestFonts);

  group('عرض القايمة الجانبية', () {
    test('مقفولة = صفر بالظبط، مش شريط ثابت', () {
      expect(shellNavWidth(open: false, labels: true), 0);
      expect(shellNavWidth(open: false, labels: false), 0);
    });

    test('مفتوحة = ٢٥٠ بالأسماء و٨٤ أيقونات بس', () {
      expect(shellNavWidth(open: true, labels: true), kNavWidth);
      expect(shellNavWidth(open: true, labels: false), kNavRailWidth);
    });

    test('درج الموبايل مابياخدش نص الشاشة ولا بيغطيها كلها', () {
      for (final w in [320.0, 360.0, 390.0, 430.0, 699.0]) {
        expect(shellDrawerWidth(w), lessThanOrEqualTo(300));
        expect(shellDrawerWidth(w), lessThan(w * .85));
      }
    });
  });

  group('الحالة بتفضل بعد إعادة التحميل', () {
    setUp(() => Browser.writeLocal('sahaba.nav.open', '1'));

    test('مفتوحة افتراضيًا لما مفيش قيمة محفوظة', () {
      Browser.removeLocal('sahaba.nav.open');
      expect(ShellCubit().state.navOpen, isTrue);
    });

    test('القفل بيتحفظ، وكيوبت جديد (إعادة تحميل) بيلاقيها مقفولة', () {
      final c = ShellCubit();
      expect(c.state.navOpen, isTrue);
      c.toggleNav();
      expect(c.state.navOpen, isFalse);
      expect(Browser.readLocal('sahaba.nav.open'), '0');

      // كيوبت جديد = الصفحة اتعملها تحميل من جديد وقرأت من المتصفح.
      expect(ShellCubit().state.navOpen, isFalse);
    });

    test('الفتح تاني بيتحفظ كمان', () {
      final c = ShellCubit()..toggleNav();
      c.toggleNav();
      expect(c.state.navOpen, isTrue);
      expect(Browser.readLocal('sahaba.nav.open'), '1');
      expect(ShellCubit().state.navOpen, isTrue);
    });

    test('التنقّل بين الشاشات مابيغيّرش حالة القايمة', () {
      final c = ShellCubit()..setNavOpen(false);
      c.go(1);
      expect(c.state.navOpen, isFalse);
      expect(Browser.readLocal('sahaba.nav.open'), '0');
    });
  });

  testWidgets('ديسكتوب: القايمة مفتوحة، والزرار بيقفلها ويفتحها', (tester) async {
    await _size(tester, const Size(1400, 900));
    Browser.writeLocal('sahaba.nav.open', '1');

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(kShellNavKey)).width, kNavWidth);

    await tester.tap(find.byKey(kShellNavToggleKey));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(kShellNavKey)).width, 0);
    expect(Browser.readLocal('sahaba.nav.open'), '0');
    // الصفحة لسه مكانها وواخدة المساحة كلها.
    expect(find.text('صفحة'), findsOneWidget);

    await tester.tap(find.byKey(kShellNavToggleKey));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(kShellNavKey)).width, kNavWidth);
    expect(Browser.readLocal('sahaba.nav.open'), '1');
  });

  testWidgets('ديسكتوب: تابلت ٨٠٠ بيعرض أيقونات بس', (tester) async {
    await _size(tester, const Size(800, 900));
    Browser.writeLocal('sahaba.nav.open', '1');
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(kShellNavKey)).width, kNavRailWidth);
  });

  testWidgets('موبايل: مفيش قايمة ثابتة، والدرج بيتفتح على الطلب وبيقفل بالكامل', (tester) async {
    await _size(tester, const Size(390, 844));
    // حتى لو القايمة محفوظة مفتوحة من الديسكتوب، الموبايل بيبدأ مقفول.
    Browser.writeLocal('sahaba.nav.open', '1');

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byKey(kShellNavKey), findsNothing);
    expect(find.byKey(kShellDrawerKey), findsNothing);

    await tester.tap(find.byKey(kShellNavToggleKey));
    await tester.pumpAndSettle();
    expect(find.byKey(kShellDrawerKey), findsOneWidget);
    expect(tester.getSize(find.byKey(kShellDrawerKey)).width, shellDrawerWidth(390));

    // الضغط بره الدرج بيقفله بالكامل (مش بيسيب نص شاشة).
    await tester.tapAt(const Offset(6, 600));
    await tester.pumpAndSettle();
    expect(find.byKey(kShellDrawerKey), findsNothing);
  });
}
