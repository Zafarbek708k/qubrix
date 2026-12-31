import 'dart:typed_data';
import '../../studio/domain/design.dart';

class SavedCode {
  const SavedCode({
    required this.payload,
    required this.format,
    this.id,
    this.design,
    this.created,
  });
  final int? id;
  final String payload, format;
  final Design? design;
  final DateTime? created;
}

abstract interface class CodeRepository {
  Future<List<SavedCode>> list();
  Future<Uint8List?> photo(int id);
  Future<void> add(SavedCode code, Uint8List? photo);
  Future<void> remove(int id);
}
