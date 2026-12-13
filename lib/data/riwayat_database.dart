import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/rekam_medis.dart';

/// Kontrak penyimpanan lokal riwayat (pola FavoriteStore Modul 9),
/// agar provider dapat diuji dengan fake tanpa database asli.
abstract class RiwayatStore {
  Future<void> tambah(RekamMedis item);
  Future<List<RekamMedis>> tampil();
  Future<void> hapus(int id);
}

/// Implementasi SQLite (sqflite): data tetap ada setelah aplikasi ditutup.
class RiwayatDatabase implements RiwayatStore {
  Database? _db;

  Future<Database> get database async {
    _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'remed_3015.db'),
      version: 3,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE riwayat(id INTEGER PRIMARY KEY, pasien_id INTEGER, json TEXT)',
        );
        await db.execute(
          'CREATE TABLE pasien_lokal(id INTEGER PRIMARY KEY, json TEXT)',
        );
        await db.execute(
          'CREATE TABLE akun_lokal(email TEXT PRIMARY KEY, json TEXT)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'CREATE TABLE IF NOT EXISTS pasien_lokal(id INTEGER PRIMARY KEY, json TEXT)',
          );
          await db.execute(
            'CREATE TABLE IF NOT EXISTS akun_lokal(email TEXT PRIMARY KEY, json TEXT)',
          );
        }
      },
    );
    return _db!;
  }

  @override
  Future<void> tambah(RekamMedis item) async {
    final db = await database;
    await db.insert(
      'riwayat',
      {
        'id': item.id,
        'pasien_id': item.pasienId,
        'json': jsonEncode(item.toJson())
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<RekamMedis>> tampil() async {
    final db = await database;
    final rows = await db.query('riwayat', orderBy: 'id DESC');
    return rows
        .map((r) => RekamMedis.fromJson(
            jsonDecode(r['json'] as String) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> hapus(int id) async {
    final db = await database;
    await db.delete('riwayat', where: 'id = ?', whereArgs: [id]);
  }
}
