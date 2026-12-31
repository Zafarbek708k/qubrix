import 'dart:convert';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanResult {
  const ScanResult(this.text, this.format);
  final String text, format;

  Uri? get link {
    final value = text.trim();
    if (RegExp(r'\s').hasMatch(value)) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !['https', 'http'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  static String formatName(String key) => switch (key) {
    'qrCode' => 'QR',
    'microQrCode' => 'Micro QR',
    'code128' => 'Code 128',
    'code39' => 'Code 39',
    'code93' => 'Code 93',
    'ean13' => 'EAN-13',
    'ean8' => 'EAN-8',
    'upcA' => 'UPC-A',
    'upcE' => 'UPC-E',
    'pdf417' => 'PDF417',
    'dataMatrix' => 'Data Matrix',
    'aztec' => 'Aztec',
    'codabar' => 'Codabar',
    'itf14' || 'itf' => 'ITF',
    'all' || 'unknown' => 'Shtrix-kod',
    _ => key,
  };

  static List<ScanResult> decode(Iterable<Barcode> codes) {
    final results = <(String, String), ScanResult>{};
    for (final barcode in codes) {
      var format = formatName(barcode.format.name);
      var value = barcode.rawValue;
      if (value == null || value.isEmpty) {
        final bytes = switch (barcode.rawDecodedBytes) {
          DecodedBarcodeBytes(:final bytes) => bytes,
          DecodedVisionBarcodeBytes(:final bytes) => bytes,
          null => null,
        };
        if (bytes != null && bytes.isNotEmpty) {
          try {
            value = utf8.decode(bytes);
          } on FormatException {
            value = base64Encode(bytes);
            format = '$format · Base64';
          }
        } else {
          value = barcode.displayValue;
        }
      }
      if (value != null && value.isNotEmpty) {
        results[(format, value)] = ScanResult(value, format);
      }
    }
    return results.values.toList();
  }
}
