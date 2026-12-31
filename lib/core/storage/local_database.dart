import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase({this.path = 'qubrix.db'});
  final String path;
  Future<Database>? _db;
  Future<Database> get database => _db ??= openDatabase(
    path,
    version: 1,
    onCreate: (db, version) => db.execute('''
      CREATE TABLE codes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        payload TEXT NOT NULL, format TEXT NOT NULL, design TEXT, photo BLOB, created INTEGER NOT NULL
      )
    '''),
  );
  Future<void> close() async {
    final db = _db;
    _db = null;
    await (await db)?.close();
  }
}
