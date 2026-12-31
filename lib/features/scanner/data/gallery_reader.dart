import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart'
    show MobileScannerController;
import 'package:zxing_lib/common.dart';
import 'package:zxing_lib/multi.dart';
import 'package:zxing_lib/zxing.dart';
import '../domain/scan_result.dart';

abstract final class GalleryReader {
  static Future<List<ScanResult>> read(
    MobileScannerController scanner,
    String path,
  ) async {
    try {
      final result = await scanner.analyzeImage(path);
      final codes = ScanResult.decode(result?.barcodes ?? []);
      if (codes.isNotEmpty) return codes;
    } catch (_) {
      // Native image analysis is unavailable on the iOS simulator, and
      // some native readers report no matches by throwing an exception.
    }
    return readBytes(await File(path).readAsBytes());
  }

  static Future<List<ScanResult>> readBytes(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final ui.ImageDescriptor descriptor;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
    } finally {
      buffer.dispose();
    }
    try {
      const maxSide = 1600;
      final scale = math.min(
        1.0,
        maxSide / math.max(descriptor.width, descriptor.height),
      );
      final codec = await descriptor.instantiateCodec(
        targetWidth: math.max(1, (descriptor.width * scale).round()),
        targetHeight: math.max(1, (descriptor.height * scale).round()),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        try {
          final pixels = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          return compute(_readPixels, (
            pixels.buffer.asUint8List(
              pixels.offsetInBytes,
              pixels.lengthInBytes,
            ),
            image.width,
            image.height,
          ));
        } finally {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  }

  static List<ScanResult> _readPixels((Uint8List, int, int) input) {
    final (rgba, width, height) = input;
    final light = Uint8List(width * height);
    for (int i = 0; i < light.length; i++) {
      final p = i * 4;
      // Flutter returns premultiplied RGBA. Composite over white.
      light[i] =
          ((rgba[p] + 2 * rgba[p + 1] + rgba[p + 2]) >> 2) + 255 - rgba[p + 3];
    }
    final reader = GenericMultipleBarcodeReader(MultiFormatReader());
    List<ScanResult> decode(Uint8List pixels, int w, int h) {
      final bitmap = BinaryBitmap(
        HybridBinarizer(RGBLuminanceSource.orig(w, h, pixels)),
      );
      try {
        final results = reader.decodeMultiple(
          bitmap,
          const DecodeHint(tryHarder: true, alsoInverted: true),
        );
        return [
          for (final result in results)
            if (result.text.isNotEmpty)
              ScanResult(
                result.text,
                ScanResult.formatName(result.barcodeFormat.name),
              ),
        ];
      } on ReaderException {
        return [];
      }
    }

    final result = decode(light, width, height);
    if (result.isNotEmpty) return result;
    // RGBLuminanceSource has no native rotation. Try vertical 1D labels.
    final rotated = Uint8List(light.length);
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        rotated[x * height + height - 1 - y] = light[y * width + x];
      }
    }
    return decode(rotated, height, width);
  }
}
