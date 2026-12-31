import 'dart:convert';
import 'dart:typed_data';
import 'package:qubrix/features/studio/domain/design.dart';

import '../../../core/storage/local_database.dart';
import '../domain/code_repository.dart';

class SavedCodes implements CodeRepository {
  SavedCodes(this.storage);
  final LocalDatabase storage;

  @override
  Future<List<SavedCode>> list() async {
    final rows = await (await storage.database).query(
      'codes',
      columns: ['id', 'payload', 'format', 'design', 'created'],
      orderBy: 'id DESC',
    );
    return rows
        .map(
          (row) => SavedCode(
            id: row['id'] as int,
            payload: row['payload'] as String,
            format: row['format'] as String,
            created: DateTime.fromMillisecondsSinceEpoch(row['created'] as int),
            design: row['design'] == null
                ? null
                : Design.fromJson(jsonDecode(row['design'] as String)),
          ),
        )
        .toList();
  }

  @override
  Future<Uint8List?> photo(int id) async {
    final rows = await (await storage.database).query(
      'codes',
      columns: ['photo'],
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.firstOrNull?['photo'] as Uint8List?;
  }

  @override
  Future<void> add(SavedCode code, Uint8List? photo) async {
    await (await storage.database).insert('codes', {
      'payload': code.payload,
      'format': code.format,
      'design': code.design == null ? null : jsonEncode(code.design),
      'photo': photo,
      'created': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> remove(int id) async {
    await (await storage.database).delete(
      'codes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
