import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';

/// Akun/profil yang mendaftar dari aplikasi (dokter per spesialisasi
/// dan pasien). Untuk Firebase, yang disimpan hanya profilnya
/// (role & spesialisasi); password diurus Firebase Authentication.
abstract class AkunStore {
  Future<void> simpan(AppUser user);
  Future<AppUser?> cariEmail(String email);
  Future<List<AppUser>> tampilDokter();
  Future<List<AppUser>> tampilSemua();
  Future<void> hapus(String email);
}

class AkunDatabase implements AkunStore {
  Database? _db;

  Future<Database> get database async {
    _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'remed_3015.db'),
      version: 3,
      onCreate: (db, version) async {
        await db.execute(
            'CREATE TABLE riwayat(id INTEGER PRIMARY KEY, pasien_id INTEGER, json TEXT)');
        await db.execute(
            'CREATE TABLE pasien_lokal(id INTEGER PRIMARY KEY, json TEXT)');
        await db.execute(
            'CREATE TABLE akun_lokal(email TEXT PRIMARY KEY, json TEXT)');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute(
            'CREATE TABLE IF NOT EXISTS pasien_lokal(id INTEGER PRIMARY KEY, json TEXT)');
        await db.execute(
            'CREATE TABLE IF NOT EXISTS akun_lokal(email TEXT PRIMARY KEY, json TEXT)');
      },
    );
    return _db!;
  }

  @override
  Future<void> simpan(AppUser user) async {
    final db = await database;
    await db.insert(
        'akun_lokal', {'email': user.email, 'json': jsonEncode(user.toJson())},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<AppUser?> cariEmail(String email) async {
    final db = await database;
    final rows = await db.query('akun_lokal',
        where: 'email = ?', whereArgs: [email.trim()], limit: 1);
    if (rows.isEmpty) return null;
    return AppUser.fromJson(
        jsonDecode(rows.first['json'] as String) as Map<String, dynamic>);
  }

  @override
  Future<List<AppUser>> tampilSemua() async {
    final db = await database;
    final rows = await db.query('akun_lokal');
    return rows
        .map((r) => AppUser.fromJson(
            jsonDecode(r['json'] as String) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> hapus(String email) async {
    final db = await database;
    await db.delete('akun_lokal', where: 'email = ?', whereArgs: [email]);
  }

  @override
  Future<List<AppUser>> tampilDokter() async {
    final db = await database;
    final rows = await db.query('akun_lokal');
    return rows
        .map((r) => AppUser.fromJson(
            jsonDecode(r['json'] as String) as Map<String, dynamic>))
        .where((u) => u.isDokter)
        .toList();
  }
}

/// Satu-satunya admin apoteker REMED 3015 (ditentukan tetap,
/// tidak bisa didaftarkan lewat halaman Daftar).
const akunApoteker = AppUser(
  id: 10,
  nama: 'Apt. Nadia Prameswari, S.Farm.',
  email: 'apoteker@remed.id',
  password: 'apoteker123',
  role: 'apoteker',
  foto: 'https://i.pravatar.cc/150?img=49',
  telepon: '081200000010',
);
