// Compiled for the GitHub Pages demo. Use the app's UTF-8 and QR settings.
import 'dart:js_interop';
import 'package:qubrix/features/studio/domain/encoder.dart';

@JS('qubrixMatrix')
external set _qr(JSFunction callback);

JSString matrix(JSString input) {
  final text = input.toDart;
  if (Encoder.validate(text, logo: false) != null) return ''.toJS;
  final qr = Encoder.encode(text);
  final rows = StringBuffer();
  for (var y = 0; y < qr.moduleCount; y++) {
    for (var x = 0; x < qr.moduleCount; x++) {
      rows.write(qr.isDark(y, x) ? '1' : '0');
    }
  }
  return rows.toString().toJS;
}

void main() => _qr = matrix.toJS;
