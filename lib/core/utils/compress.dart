import 'dart:typed_data';

// 2026-12-12: كان deferred (الـcodec ينزّل عند أول اختيار صورة)، لكن Flutter 3.50.1 بيرفض
// --web-content-hash مع أي deferred import — والفلاج ده هو اللي بيخلّي أسماء الملفات متشابهة
// في الكاش immutable. فبقى import عادي: الـcodec (بضعة مئات ك.ب) بينزل مع أول تحميل.
import 'compress_impl.dart' as impl;
import 'prepared_image.dart';

export 'prepared_image.dart';

/// Compresses any picked image so uploads stay small and consistent.
/// The codec is part of the main bundle now (see the import note above).
Future<PreparedImage?> prepareImage(Uint8List input,
    {int maxDim = 1600, int maxBytes = 300 * 1024}) async {
  return impl.prepareImage(input, maxDim: maxDim, maxBytes: maxBytes);
}
