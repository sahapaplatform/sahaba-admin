import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sahaba_admin/core/utils/compress.dart';

/// الضغط بقى محمول بشكل مؤجّل (deferred) عشان الكوديك ما ينزلش مع أول تحميل.
/// الاختبار بيتأكد إن التحميل المؤجّل بيشتغل فعلًا وإن الصورة بتطلع JPEG صغيرة.
void main() {
  test('prepareImage بتحمّل الكوديك المؤجّل وبترجّع JPEG', () async {
    final big = img.Image(width: 2400, height: 1600);
    img.fill(big, color: img.ColorRgb8(20, 120, 80));
    final input = Uint8List.fromList(img.encodePng(big));

    final out = await prepareImage(input);
    expect(out, isNotNull);
    expect(out!.ext, 'jpg');
    expect(out.width, 1600, reason: 'أطول ضلع بيتقصّر على 1600');
    expect(out.bytes.length, lessThan(300 * 1024), reason: 'الحد الأقصى المطلوب للرفع');
    expect(out.bytes.sublist(0, 2), [0xFF, 0xD8], reason: 'بداية ملف JPEG');
  });

  test('مدخل مش صورة ⇒ null مش استثناء', () async {
    expect(await prepareImage(Uint8List.fromList([1, 2, 3, 4])), isNull);
  });
}
