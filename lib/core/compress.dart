import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// Result of preparing an image for upload.
class PreparedImage {
  final Uint8List bytes;
  final String ext; // always 'jpg' today
  final int width;
  final int height;
  final int originalBytes;
  const PreparedImage(this.bytes, this.ext, this.width, this.height, this.originalBytes);

  String get summary => '${(originalBytes / 1024).round()}KB → ${(bytes.length / 1024).round()}KB ($width×$height)';
}

/// Compresses any picked image so uploads stay small and consistent:
/// longest side capped at [maxDim], re-encoded as JPEG, quality stepped down
/// until the file fits [maxBytes].
Future<PreparedImage?> prepareImage(Uint8List input, {int maxDim = 1600, int maxBytes = 300 * 1024}) async {
  final original = input.length;
  img.Image? decoded;
  try {
    decoded = img.decodeImage(input);
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) return null;

  var work = decoded;
  // Auto-orient using EXIF, then flatten transparency onto white so JPEG looks right.
  work = img.bakeOrientation(work);
  if (work.hasAlpha) {
    final flat = img.Image(width: work.width, height: work.height, numChannels: 3);
    img.fill(flat, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(flat, work);
    work = flat;
  }
  if (work.width > maxDim || work.height > maxDim) {
    work = work.width >= work.height
        ? img.copyResize(work, width: maxDim, interpolation: img.Interpolation.average)
        : img.copyResize(work, height: maxDim, interpolation: img.Interpolation.average);
  }

  var quality = 85;
  var out = Uint8List.fromList(img.encodeJpg(work, quality: quality));
  while (out.length > maxBytes && quality > 45) {
    quality -= 10;
    out = Uint8List.fromList(img.encodeJpg(work, quality: quality));
  }
  var dim = 1600;
  while (out.length > maxBytes && dim > 700) {
    dim = (dim * 3) ~/ 4;
    final smaller = work.width >= work.height
        ? img.copyResize(work, width: dim, interpolation: img.Interpolation.average)
        : img.copyResize(work, height: dim, interpolation: img.Interpolation.average);
    out = Uint8List.fromList(img.encodeJpg(smaller, quality: 70));
    work = smaller;
  }
  return PreparedImage(out, 'jpg', work.width, work.height, original);
}
