import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:qubrix/features/scanner/data/gallery_reader.dart';
import 'package:qubrix/features/studio/domain/design.dart';
import 'package:qubrix/features/studio/domain/encoder.dart';
import 'package:qubrix/features/studio/presentation/widgets/qr_painter.dart';
import 'package:zxing_lib/zxing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Read generated PNGs without mobile camera APIs', () async {
    const text = 'https://example.uz/path?foo=123';
    final matrix = Encoder.encode(text);
    for (final item in presets.entries) {
      final png = await QrPainter(
        matrix,
        item.value.copyWith(art: Artwork.heart),
      ).png();
      final codes = await GalleryReader.readBytes(png);
      expect(codes.map((r) => r.text), contains(text), reason: item.key);
    }
  });
  test('Read a real EAN-13, a vertical Code 128 and a blank picture', () async {
    for (final (format, text) in [
      (BarcodeFormat.ean13, '5901234123457'),
      (BarcodeFormat.code128, 'QUBRIX-012345'),
    ]) {
      final bits = MultiFormatWriter().encode(text, format, 520, 210);
      final image = img.Image(width: bits.width, height: bits.height);
      for (final pixel in image) {
        final v = bits.get(pixel.x, pixel.y) ? 0 : 255;
        pixel.setRgb(v, v, v);
      }
      final png = img.encodePng(
        format == BarcodeFormat.code128
            ? img.copyRotate(image, angle: 90)
            : image,
      );
      final codes = await GalleryReader.readBytes(png);
      expect(codes.map((r) => r.text), contains(text));
    }
    expect(
      await GalleryReader.readBytes(
        img.encodePng(img.Image(width: 200, height: 200)),
      ),
      isEmpty,
    );
  });
}
