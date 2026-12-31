// Run with flutter test tool/brand_test.dart after changes to BrandPainter.
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:image/image.dart' as img;
import 'package:flutter_test/flutter_test.dart';
import 'package:qubrix/core/theme/brand.dart';

Future<void> render(
  String path,
  int side, {
  bool full = false,
  bool rgb = false,
}) async {
  final recorder = PictureRecorder();
  BrandPainter(
    fullBleed: full,
  ).paint(Canvas(recorder), Size.square(side.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(side, side);
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  final png = bytes!.buffer.asUint8List();
  await File(path).writeAsBytes(
    rgb ? img.encodePng(img.decodePng(png)!.convert(numChannels: 3)) : png,
  );
  image.dispose();
  picture.dispose();
}

void main() {
  test('Generate launcher and splash icons', () async {
    await Directory('assets').create(recursive: true);
    await render('assets/app-icon-500.png', 500);
    await render('assets/play-store-icon-512.png', 512, full: true);
    const ios = 'ios/Runner/Assets.xcassets';
    const icons = '$ios/AppIcon.appiconset';
    final contents = jsonDecode(
      File('$icons/Contents.json').readAsStringSync(),
    );
    for (final item in contents['images']) {
      final size = double.parse(item['size'].split('x').first);
      final scale = int.parse(item['scale'][0]);
      await render(
        '$icons/${item["filename"]}',
        (size * scale).round(),
        full: true,
        rgb: true,
      );
    }
    for (int i = 1; i <= 3; i++) {
      await render(
        '$ios/LaunchImage.imageset/LaunchImage${i == 1 ? "" : "@${i}x"}.png',
        i * 88,
      );
    }
    for (final entry in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      await render(
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        entry.value,
      );
    }
  });
}
