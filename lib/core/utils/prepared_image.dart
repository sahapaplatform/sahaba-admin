import 'dart:typed_data';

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
