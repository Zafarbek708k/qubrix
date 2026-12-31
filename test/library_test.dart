import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:qubrix/core/storage/local_database.dart';
import 'package:qubrix/features/library/data/saved_codes.dart';
import 'package:qubrix/features/library/domain/code_repository.dart';
import 'package:qubrix/features/studio/domain/design.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test(
    'Reopen SQLite, read exact payload, style and photo bytes, then delete',
    () async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final directory = await Directory.systemTemp.createTemp('qubrix-test-');
      final database = LocalDatabase(path: '${directory.path}/test.db');
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });
      final repo = SavedCodes(database);
      final photo = Uint8List.fromList([1, 2, 3, 4, 5]);
      final design = presets['Olcha']!.copyWith(art: Artwork.image);
      await repo.add(
        SavedCode(payload: '💡 \n', format: 'QR', design: design),
        photo,
      );
      await repo.add(
        const SavedCode(payload: '00000001', format: 'EAN-8'),
        null,
      );
      await database.close();
      final all = await repo.list();
      expect(all.first.payload, '00000001');
      expect(all.last.payload, '💡 \n');
      expect(all.last.design!.toJson(), design.toJson());
      expect(await repo.photo(all.last.id!), photo);
      await repo.remove(all.last.id!);
      expect(await repo.photo(all.last.id!), isNull);
      expect(await repo.list(), hasLength(1));
    },
  );
}
