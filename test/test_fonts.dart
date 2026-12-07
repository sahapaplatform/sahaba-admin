import 'dart:io';

import 'package:flutter/services.dart';

/// خطوط الاختبار: Cairo زى التطبيق + خط أيقونات Material، عشان الـgolden
/// يبان زى الشكل الحقيقى بدل مربعات فاضية مكان الأيقونات.
Future<void> loadTestFonts() async {
  final cairo = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    cairo.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await cairo.load();
  await _loadMaterialIcons();
}

Future<void> _loadMaterialIcons() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final p in [
    if (root != null && root.isNotEmpty) '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]) {
    final f = File(p);
    if (!f.existsSync()) continue;
    // قراءة متزامنة: جوه testWidgets الـFuture الحقيقى بيتعلّق (fake async).
    final bytes = f.readAsBytesSync();
    final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
    return;
  }
}
