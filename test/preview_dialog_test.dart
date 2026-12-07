// صورة لنافذة النظام المشتركة (FormDialog) للمراجعة البصرية. مش golden test.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/theme.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/core/theme/app_spacing.dart';
import 'package:sahaba_admin/core/widgets/feedback.dart';
import 'package:sahaba_admin/core/widgets/loader.dart';

import 'test_fonts.dart';

Future<void> _shot(WidgetTester tester, Widget dialog, String name) async {
  await loadTestFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(560, 520);
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(560, 520));
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MaterialApp(
      theme: buildTheme(),
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(body: Center(child: dialog)),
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

void main() {
  testWidgets('صورة نافذة التأكيد المشتركة', (tester) async {
    await _shot(
      tester,
      const FormDialog(
        title: 'مسح تصنيف رئيسي "مطاعم"؟',
        width: AppSizes.dialogMd,
        scroll: false,
        confirmLabel: kDeleteIt,
        child: Text(kStoreTypeDeleteConfirm),
      ),
      'dialog_confirm',
    );
  });

  testWidgets('صورة نافذة فورم + سبينر', (tester) async {
    await _shot(
      tester,
      const FormDialog(
        title: 'كود تفعيل المندوب',
        width: AppSizes.dialogSm,
        confirmLabel: kSave,
        busy: true,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(decoration: InputDecoration(labelText: kName)),
          SizedBox(height: AppSpacing.sm),
          TextField(decoration: InputDecoration(labelText: kPhone)),
          SizedBox(height: AppSpacing.md),
          AppSpinner.page(),
        ]),
      ),
      'dialog_form_busy',
    );
  });
}
