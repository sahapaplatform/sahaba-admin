// صور لنصوص الإعلانات للمراجعة البصرية. مش golden test.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/theme.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/core/theme/app_colors.dart';
import 'package:sahaba_admin/core/theme/app_spacing.dart';
import 'package:sahaba_admin/core/theme/app_text.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_text.dart';
import 'package:sahaba_admin/features/restaurants/presentation/restaurants_page.dart';

import 'test_fonts.dart';

const _w = 390.0;

Future<void> _shot(WidgetTester tester, Widget body, String name,
    {double h = 300}) async {
  await loadTestFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(_w, h);
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(Size(_w, h));
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MaterialApp(
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(
        backgroundColor: kWhite,
        body: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: body),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('/tmp/preview')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  await tester.pumpWidget(const SizedBox());
}

Widget _card(List<Widget> children) => Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: kInkSoft.withValues(alpha: .25)),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );

Widget _switchRow(String label, bool on) => Row(children: [
      Expanded(
        child: Text(label,
            style: const TextStyle(fontSize: AppText.sizeMd, color: kInk)),
      ),
      Switch(value: on, onChanged: (_) {}),
    ]);

void main() {
  testWidgets('صورة سطر الإعلانات في بطاقة المتجر — مفتاح مفتوح وحملة شغالة',
      (tester) async {
    await _shot(
      tester,
      _card([
        _switchRow(kAdsEnabled, true),
        AdsStateLine(
          enabled: true,
          restaurantId: 'demo',
          loader: () async => [
            {
              'total_amount': 450,
              'days_used': 6,
              'days_purchased': 15,
            }
          ],
        ),
      ]),
      'ads_store_line_on',
      h: 150,
    );
  });

  testWidgets('صورة سطر الإعلانات — مفتاح مقفول ومفيش حملة', (tester) async {
    await _shot(
      tester,
      _card([
        _switchRow(kAdsEnabled, false),
        AdsStateLine(
          enabled: false,
          restaurantId: 'demo',
          loader: () async => [],
        ),
      ]),
      'ads_store_line_off',
      h: 150,
    );
  });

  testWidgets('صورة سطور سعر الإعلان: سطر عام فوق + سطر لكل تصنيف', (tester) async {
    await _shot(
      tester,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(allCategoriesAdsPriceLine(40),
            style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
        const SizedBox(height: AppSpacing.md),
        _card([
          Row(children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: kBrandSoft,
              child: Text('م',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18, color: kBrand)),
            ),
            AppSpacing.hGapSm,
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مطاعم',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: AppText.sizeMd)),
                  Text('مطاعم وكافيهات  •  ترتيب 1  •  42 متجر',
                      style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
                ],
              ),
            ),
            Switch(value: true, onChanged: (_) {}),
          ]),
          const SizedBox(height: AppSpacing.xs),
          Text(categoryAdsPriceLine(15),
              style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
        ]),
        const SizedBox(height: AppSpacing.md),
        _card([
          Row(children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: kBrandSoft,
              child: Text('ك',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18, color: kBrand)),
            ),
            AppSpacing.hGapSm,
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('كافيه',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: AppText.sizeMd)),
                  Text('كافيهات  •  ترتيب 2  •  8 متاجر',
                      style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
                ],
              ),
            ),
            Switch(value: true, onChanged: (_) {}),
          ]),
          const SizedBox(height: AppSpacing.xs),
          const Text(kAdsNoCustomPrice,
              style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
        ]),
      ]),
      'ads_category_prices',
      h: 300,
    );
  });
}
