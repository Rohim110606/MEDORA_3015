import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/pasien.dart';

/// Kontrak penyimpanan pasien yang didaftarkan admin.
/// API GitHub bersifat statis (GET saja), jadi pasien baru disimpan
/// di SQLite perangkat. Bila nanti ada backend, implementasi ini
/// diganti POST /pasien ke server tanpa mengubah halaman/provider.
abstract class PasienStore {
  Future<void> tambah(Pasien pasien);
  Future<List<Pasien>> tampil();
  Future<void> hapus(int id);
}

class PasienDatabase implements PasienStore {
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
  Future<void> tambah(Pasien pasien) async {
    final db = await database;
    await db.insert(
      'pasien_lokal',
      {'id': pasien.id, 'json': jsonEncode(pasien.toJson())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<Pasien>> tampil() async {
    final db = await database;
    final rows = await db.query('pasien_lokal', orderBy: 'id DESC');
    return rows
        .map((r) => Pasien.fromJson(
            jsonDecode(r['json'] as String) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> hapus(int id) async {
    final db = await database;
    await db.delete('pasien_lokal', where: 'id = ?', whereArgs: [id]);
  }
}
