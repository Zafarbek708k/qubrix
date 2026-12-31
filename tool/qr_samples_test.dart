// Generate PNG fixtures for an independent reader, e.g. Vision.
import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:qubrix/features/studio/domain/design.dart';
import 'package:qubrix/features/studio/domain/encoder.dart';
import 'package:qubrix/features/studio/presentation/widgets/qr_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Export samples', () async {
    final dir = await Directory('build/qr-samples').create(recursive: true);
    final photo = await instantiateImageCodec(
      File(
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png',
      ).readAsBytesSync(),
    );
    final image = (await photo.getNextFrame()).image;
    for (final length in [0, 70]) {
      final matrix = Encoder.encode("https://example.org/${'x' * length}");
      for (final entry in presets.entries) {
        for (final art in ['plain', 'logo', 'backdrop']) {
          final design = art == 'plain'
              ? entry.value
              : entry.value.copyWith(
                  art: Artwork.image,
                  size: .20,
                  mode: art == 'logo' ? PhotoMode.logo : PhotoMode.background,
                );
          final bytes = await QrPainter(matrix, design, photo: image).png();
          await File(
            '${dir.path}/${entry.key}-$art-$length.png',
          ).writeAsBytes(bytes);
        }
      }
    }
    image.dispose();
    photo.dispose();
  });
}
