
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/laporan.dart';

class SQLiteHelper {
  SQLiteHelper._();

  static final SQLiteHelper instance = SQLiteHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      join(dbPath, 'taman_kota.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE laporan_kota (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            judul TEXT NOT NULL,
            alamat TEXT NOT NULL,
            tanggal_rawat TEXT NOT NULL,
            selesai INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_laporan_kota
          ON laporan_kota(user_id)
        ''');
      },
    );

    return _database!;
  }

  Future<void> replaceForUser(
    String userId,
    List<Laporan> items,
  ) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'laporan_kota',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      for (final item in items) {
        await txn.insert(
          'laporan_kota',
          item.toSQLiteMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Laporan>> getLocalLaporan(
    String userId,
  ) async {
    final db = await database;

    final result = await db.query(
      'laporan_kota',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'tanggal_rawat DESC',
    );

    return result.map((e) => Laporan.fromMap(e)).toList();
  }
}
