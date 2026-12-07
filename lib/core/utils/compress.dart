import 'dart:typed_data';

// Deferred: the image codec is a few hundred KB that only matters when someone
// actually picks a photo, so it stays out of the first download and loads on
// the first pick.
import 'compress_impl.dart' deferred as impl;
import 'prepared_image.dart';

export 'prepared_image.dart';

/// Compresses any picked image so uploads stay small and consistent.
/// Loads the codec on first use, then hands off to the real implementation.
Future<PreparedImage?> prepareImage(Uint8List input,
    {int maxDim = 1600, int maxBytes = 300 * 1024}) async {
  await impl.loadLibrary();
  return impl.prepareImage(input, maxDim: maxDim, maxBytes: maxBytes);
}
