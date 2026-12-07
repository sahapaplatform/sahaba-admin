import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/ads/domain/ads_prices_repo.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_prices_page.dart';
import 'package:sahaba_admin/features/ads/state/ads_prices_cubit.dart';

import 'ads_prices_fakes.dart';

Widget _app(FakeAdsPricesRepo repo) => MaterialApp(
  theme: ThemeData(fontFamily: 'Cairo'),
  home: Scaffold(body: AdsPricesPage(repo: repo)),
);

Future<void> _open(WidgetTester tester, FakeAdsPricesRepo repo) async {
  await tester.binding.setSurfaceSize(const Size(900, 900));
  await tester.pumpWidget(_app(repo));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _end(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  group('AdsPricesCubit', () {
    test('التحميل بيقرا الأسعار والتصنيفات', () async {
      final repo = FakeAdsPricesRepo();
      final c = AdsPricesCubit(repo: repo);
      final cfg = await c.state.future!;
      expect(cfg['daily_price'], 15);
      expect(cfg['all_daily_price'], 40);
      expect((cfg['categories'] as List).length, 3);
      await c.close();
    });

    test('حفظ سعر تصنيف: بينادى الـrepo بالرقم ويرجّع رسالة نجاح', () async {
      final repo = FakeAdsPricesRepo();
      final c = AdsPricesCubit(repo: repo);
      await c.state.future;
      repo.calls.clear();

      final (msg, isError) = await c.saveCategory(kAdsPricesSample['categories'][0] as Map<String, dynamic>, ' 25 ');

      expect(isError, isFalse);
      expect(msg, kAdsPriceSaved);
      expect(repo.calls, contains('category c1 25'));
      expect(repo.calls, contains('clear'));
      expect(c.state.savingId, isNull);
      await c.close();
    });

    test('خانة فاضية = مسح السعر الخاص (null) والرجوع للسعر العام', () async {
      final repo = FakeAdsPricesRepo();
      final c = AdsPricesCubit(repo: repo);
      await c.state.future;
      repo.calls.clear();

      final (msg, isError) = await c.saveCategory(kAdsPricesSample['categories'][0] as Map<String, dynamic>, '   ');

      expect(isError, isFalse);
      expect(msg, kAdsPriceCleared);
      expect(repo.calls, contains('category c1 null'));
      await c.close();
    });

    for (final bad in ['0', '-5', 'abc', '100001', '5,5']) {
      test('سعر غير صالح "$bad" بيترفض من غير نداء', () async {
        final repo = FakeAdsPricesRepo();
        final c = AdsPricesCubit(repo: repo);
        await c.state.future;
        repo.calls.clear();

        final (msg, isError) = await c.saveCategory(kAdsPricesSample['categories'][0] as Map<String, dynamic>, bad);

        expect(isError, isTrue);
        expect(msg, kAdsPriceInvalid);
        expect(repo.calls.where((x) => x.startsWith('category')), isEmpty);
        expect(c.state.savingId, isNull);
        await c.close();
      });
    }

    test('فشل السيرفر بيرجّع رسالة خطأ مش استثناء', () async {
      final repo = FakeAdsPricesRepo()..failWith = Exception('الخادم رفض');
      final c = AdsPricesCubit(repo: repo);
      try {
        await c.state.future;
      } catch (_) {}

      final (msg, isError) = await c.saveCategory({'id': 'c1'}, '25');

      expect(isError, isTrue);
      expect(msg.isNotEmpty, isTrue);
      expect(c.state.savingId, isNull);
      await c.close();
    });

    test('سعر «كل التصنيفات» بيروح للإعدادات كرقم نصى', () async {
      final repo = FakeAdsPricesRepo();
      final c = AdsPricesCubit(repo: repo);
      await c.state.future;
      repo.calls.clear();

      final (msg, isError) = await c.saveAll('45');

      expect(isError, isFalse);
      expect(msg, kAdsPriceSaved);
      expect(repo.calls, contains('all 45'));
      await c.close();
    });

    test('مسح سعر «كل التصنيفات» بيبعت null', () async {
      final repo = FakeAdsPricesRepo();
      final c = AdsPricesCubit(repo: repo);
      await c.state.future;
      repo.calls.clear();

      final (_, isError) = await c.saveAll('');

      expect(isError, isFalse);
      expect(repo.calls, contains('all null'));
      await c.close();
    });

    test('الرقم النصى للأسعار: 40.0 تبقى "40" و12.5 تفضل "12.5"', () {
      expect(numText(40), '40');
      expect(numText(12.5), '12.5');
      expect(numText(15.0), '15');
    });
  });

  testWidgets('الشاشة بترسم سعر كل تصنيف والسعر الفعّال', (tester) async {
    final repo = FakeAdsPricesRepo();
    await _open(tester, repo);

    expect(find.text(kAdsAllCategories), findsOneWidget);
    expect(find.text('مطاعم'), findsOneWidget);
    expect(find.text('حلويات'), findsOneWidget);
    expect(find.textContaining(kAdsEffective), findsNWidgets(3));
    expect(find.byType(TextField), findsNWidgets(4)); // الكل + ٣ تصنيفات
    await _end(tester);
  });

  testWidgets('تعديل سعر تصنيف فى مكانه بيحفظه', (tester) async {
    final repo = FakeAdsPricesRepo();
    await _open(tester, repo);

    await tester.enterText(find.byType(TextField).at(1), '25');
    await tester.tap(find.byIcon(Icons.check_circle_outline).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('category c1 25'));
    expect(find.text(kAdsPriceSaved), findsOneWidget);
    await _end(tester);
  });

  testWidgets('تفريغ الخانة وحفظها بيرجّع التصنيف للسعر العام', (tester) async {
    final repo = FakeAdsPricesRepo();
    await _open(tester, repo);

    await tester.enterText(find.byType(TextField).at(1), '');
    await tester.tap(find.byIcon(Icons.check_circle_outline).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('category c1 null'));
    expect(find.text(kAdsPriceCleared), findsOneWidget);
    await _end(tester);
  });

  testWidgets('سعر «كل التصنيفات» بيتحفظ من صفه', (tester) async {
    final repo = FakeAdsPricesRepo();
    await _open(tester, repo);

    await tester.enterText(find.byType(TextField).first, '45');
    await tester.tap(find.byIcon(Icons.check_circle_outline).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.calls, contains('all 45'));
    await _end(tester);
  });

  testWidgets('سعر غير صالح بيظهر كرسالة ومابيتحفظش', (tester) async {
    final repo = FakeAdsPricesRepo();
    await _open(tester, repo);

    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.byIcon(Icons.check_circle_outline).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(kAdsPriceInvalid), findsOneWidget);
    expect(repo.calls.where((x) => x.startsWith('category')), isEmpty);
    await _end(tester);
  });
}
