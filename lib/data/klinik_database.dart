import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Penyimpanan lokal generik data klinik (poli, ruangan, jadwal,
/// obat, catatan keperawatan, laboratorium, notifikasi).
///
/// API GitHub bersifat statis (GET saja), jadi data awal dibaca dari
/// API lalu perubahan dari aplikasi (admin mengelola poli/jadwal,
/// perawat mencatat tanda vital, apoteker mengelola stok, dst.)
/// disimpan di SQLite perangkat sebagai salinan lokal yang menimpa
/// salinan API dengan id yang sama — pola yang sama dengan
/// gabungRekamMedis. Database terpisah agar remed_3015.db lama
/// tidak perlu dimigrasi.
abstract class KlinikStore {
  Future<void> simpan(String koleksi, int id, Map<String, dynamic> json);
  Future<List<Map<String, dynamic>>> tampil(String koleksi);
  Future<void> hapus(String koleksi, int id);
}

class KlinikDatabase implements KlinikStore {
  Database? _db;

  Future<Database> get database async {
    _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'remed_klinik.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
            'CREATE TABLE entitas(koleksi TEXT, id INTEGER, json TEXT, '
            'PRIMARY KEY(koleksi, id))');
      },
    );
    return _db!;
  }

  @override
  Future<void> simpan(String koleksi, int id, Map<String, dynamic> json) async {
    final db = await database;
    await db.insert(
      'entitas',
      {'koleksi': koleksi, 'id': id, 'json': jsonEncode(json)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> tampil(String koleksi) async {
    final db = await database;
    final rows = await db.query('entitas',
        where: 'koleksi = ?', whereArgs: [koleksi], orderBy: 'id DESC');
    return rows
        .map((r) => jsonDecode(r['json'] as String) as Map<String, dynamic>)
        .toList();
  }

  @override
  Future<void> hapus(String koleksi, int id) async {
    final db = await database;
    await db.delete('entitas',
        where: 'koleksi = ? AND id = ?', whereArgs: [koleksi, id]);
  }
}
