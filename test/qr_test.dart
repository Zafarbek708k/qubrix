import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mobile_scanner/mobile_scanner.dart' hide Barcode;
import 'package:mobile_scanner/mobile_scanner.dart' as scanner show Barcode;
import 'package:qubrix/features/scanner/domain/scan_result.dart';
import 'package:qubrix/features/studio/domain/design.dart';
import 'package:qubrix/features/studio/domain/encoder.dart';
import 'package:qubrix/features/studio/presentation/studio_cubit.dart';
import 'package:qubrix/features/studio/presentation/widgets/qr_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('QR and linear formats, raw payload, UTF-8 and binary, duplicates', () {
    const qr = scanner.Barcode(
      format: BarcodeFormat.qrCode,
      rawValue: '  Salom!\n',
      displayValue: 'Salom!',
    );
    final codes = ScanResult.decode([
      qr,
      qr,
      const scanner.Barcode(
        format: BarcodeFormat.ean13,
        rawValue: '0123456789123',
      ),
      scanner.Barcode(
        format: BarcodeFormat.code128,
        rawDecodedBytes: DecodedBarcodeBytes(
          bytes: Uint8List.fromList(utf8.encode('A💡')),
        ),
      ),
      scanner.Barcode(
        format: BarcodeFormat.dataMatrix,
        rawDecodedBytes: DecodedBarcodeBytes(
          bytes: Uint8List.fromList([255, 3]),
        ),
      ),
      const scanner.Barcode(),
    ]);
    expect(codes.map((c) => c.text), [
      '  Salom!\n',
      '0123456789123',
      'A💡',
      '/wM=',
    ]);
    expect(codes.map((c) => c.format), [
      'QR',
      'EAN-13',
      'Code 128',
      'Data Matrix · Base64',
    ]);
  });
  test('Only explicit web links with host open', () {
    expect(
      const ScanResult('https://example.org', 'QR').link?.host,
      'example.org',
    );
    for (final text in [
      'javascript:example',
      'http:',
      'tel:999',
      'https://user@example.org',
      'sample',
      'https://abc def.com',
    ]) {
      expect(ScanResult(text, 'QR').link, isNull);
    }
  });
  test('Capacity checked on UTF-8 bytes, long inputs still generate a QR', () {
    expect(Encoder.validate('💡' * 319, logo: true), isNotNull);
    expect(Encoder.validate('💡' * 319, logo: false), isNull);
    expect(Encoder.validate('a' * 2954, logo: false), isNotNull);
    for (final count in [1273, 1663, 2331, 2953]) {
      expect(Encoder.encode('a' * count).moduleCount, 177);
    }
  });
  test(
    'Empty text and oversized inputs never export sample or stale contents',
    () async {
      final cubit = StudioCubit();
      expect(cubit.state.canExport, isFalse);
      cubit.updateText('example.uz');
      expect(cubit.state.canExport, isTrue);
      cubit.updateText('a' * 3000);
      expect(cubit.state.matrix, isNull);
      cubit.updateText('b' * 700);
      cubit.updateText('end');
      await Future<void>.delayed(const Duration(milliseconds: 240));
      expect(cubit.state.matrix!.moduleCount, 29);
      cubit.reset();
      expect(cubit.state.canExport, isFalse);
      await cubit.close();
    },
  );
  test('Every preset survives JSON storage and has sufficient contrast', () {
    for (final d in presets.values) {
      expect(d.contrast, greaterThanOrEqualTo(3.5));
      final design = d.copyWith(
        art: Artwork.image,
        mode: PhotoMode.background,
        size: .12,
        roundness: .43,
      );
      expect(
        Design.fromJson(jsonDecode(jsonEncode(design))).toJson(),
        design.toJson(),
      );
    }
  });
  test('PNG is square with opaque four-module border', () async {
    final matrix = Encoder.encode('Salom 👋');
    final data = await QrPainter(matrix, const Design()).png();
    final png = img.decodePng(data)!;
    expect(png.width, png.height);
    expect(png.width, greaterThanOrEqualTo(1536));
    final unit = png.width ~/ (matrix.moduleCount + 8);
    for (int i = 0; i < png.width; i += unit) {
      expect(png.getPixel(i, 4 * unit - 1).luminance, closeTo(255, 1));
      expect(png.getPixel(i, 0).a, 255);
    }
  });
}
