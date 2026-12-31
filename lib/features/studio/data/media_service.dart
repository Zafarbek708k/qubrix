import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

abstract final class MediaService {
  static const _channel = MethodChannel('qubrix/media');
  static Future<bool> copy(Uint8List png) async =>
      await _channel.invokeMethod<bool>('copy', png) ?? false;
  static Future<bool> save(Uint8List png) async =>
      await _channel.invokeMethod<bool>('save', png) ?? false;
  static Future<void> settings() async {
    await _channel.invokeMethod<bool>('settings');
  }

  static Future<void> sharePng(Uint8List png, Rect origin) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: [
          'Qubrix-${DateTime.now().millisecondsSinceEpoch}.png',
        ],
        sharePositionOrigin: origin,
      ),
    );
  }

  static Future<Uint8List?> pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
      maxWidth: 1000,
      maxHeight: 1000,
    );
    if (file == null) return null;
    // Keep a square, metadata-free PNG small enough for a SQLite cursor row.
    final codec = await instantiateImageCodec(await file.readAsBytes());
    try {
      final source = (await codec.getNextFrame()).image;
      final side = Size(source.width.toDouble(), source.height.toDouble());
      final crop = Rect.fromCenter(
        center: side.center(Offset.zero),
        width: side.shortestSide,
        height: side.shortestSide,
      );
      final pixels = side.shortestSide.clamp(1, 620).toInt();
      final recorder = PictureRecorder();
      Canvas(recorder).drawImageRect(
        source,
        crop,
        Offset.zero & Size.square(pixels.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      source.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(pixels, pixels);
      picture.dispose();
      try {
        final data = (await image.toByteData(format: ImageByteFormat.png))!;
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }
}
