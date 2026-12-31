import 'dart:convert';
import 'package:qr/qr.dart';

abstract final class Encoder {
  static const sample = 'Qubrix QR Studio';
  static const capacity = 2953;
  static const logoCapacity = 1273;

  static String? validate(String text, {required bool logo}) {
    if (text.trim().isEmpty) return 'Havola yoki matn kiriting';
    final length = utf8.encode(text).length;
    if (length > capacity) return 'Matn juda uzun. Eng ko‘pi $capacity bayt.';
    if (logo && length > logoCapacity) {
      return 'Logotip bilan $logoCapacity baytgacha. Matnni qisqartiring yoki logotipni olib tashlang.';
    }
    return null;
  }

  static QrImage encode(String text) {
    final length = utf8.encode(text).length;
    final level = switch (length) {
      <= logoCapacity => QrErrorCorrectLevel.H,
      <= 1663 => QrErrorCorrectLevel.Q,
      <= 2331 => QrErrorCorrectLevel.M,
      _ => QrErrorCorrectLevel.L,
    };
    final code = QrCode.fromData(data: text, errorCorrectLevel: level);
    // Leave room for central images even for very short payloads.
    return QrImage(
      code.typeNumber < 3 ? (QrCode(3, level)..addData(text)) : code,
    );
  }
}
