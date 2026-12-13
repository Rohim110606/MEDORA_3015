import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dokter.dart';
import '../models/pasien.dart';
import '../models/rekam_medis.dart';
import '../models/app_user.dart';
import '../models/klinik.dart';

/// Semua komunikasi REMED dengan REST API ada di class ini (pola Modul 8).
/// Widget tidak memanggil http secara langsung.
///
/// Sumber data: repo remed-api (raw GitHub, sekali klik tampil JSON).
/// Untuk CRUD penuh (POST/PUT/DELETE) jalankan json-server dari db.json
/// repo yang sama, lalu ganti [baseUrl] ke alamat server tersebut.
class RemedService {
  RemedService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const baseUrl =
      'https://raw.githubusercontent.com/rohim110606/remed-api/main/api';
  static const _timeout = Duration(seconds: 10);

  Future<List<AppUser>> fetchUsers() async {
    final data = await _getList('$baseUrl/users.json');
    return data.map(AppUser.fromJson).toList();
  }

  Future<List<Dokter>> fetchDokter() async {
    final data = await _getList('$baseUrl/dokter.json');
    return data.map(Dokter.fromJson).toList();
  }

  Future<List<Pasien>> fetchPasien() async {
    final data = await _getList('$baseUrl/pasien.json');
    return data.map(Pasien.fromJson).toList();
  }

  Future<List<RekamMedis>> fetchRekamMedis() async {
    final data = await _getList('$baseUrl/rekam-medis.json');
    return data.map(RekamMedis.fromJson).toList();
  }

  /// Riwayat milik satu pasien — dipakai halaman Pasien (read-only).
  /// Disaring dari rekam-medis.json (file per pasien sudah tidak ada
  /// di API, memanggilnya akan 404).
  Future<List<RekamMedis>> fetchRiwayatPasien(int pasienId) async {
    final semua = await fetchRekamMedis();
    return semua.where((r) => r.pasienId == pasienId).toList();
  }

  /// Detail satu rekam medis / detail penyakit, dicari dari
  /// rekam-medis.json berdasarkan id.
  Future<RekamMedis> fetchDetailRekamMedis(int id) async {
    final semua = await fetchRekamMedis();
    for (final r in semua) {
      if (r.id == id) return r;
    }
    throw RemedServiceException('Rekam medis $id tidak ditemukan');
  }

  // --- Data klinik lima peran (endpoint API terbaru) ---

  Future<List<AppUser>> fetchPerawat() async {
    final data = await _getList('$baseUrl/perawat.json');
    return data.map(AppUser.fromJson).toList();
  }

  Future<List<Poli>> fetchPoli() async {
    final data = await _getList('$baseUrl/poli.json');
    return data.map(Poli.fromJson).toList();
  }

  Future<List<Ruangan>> fetchRuangan() async {
    final data = await _getList('$baseUrl/ruangan.json');
    return data.map(Ruangan.fromJson).toList();
  }

  Future<List<JadwalDokter>> fetchJadwalDokter() async {
    final data = await _getList('$baseUrl/jadwal-dokter.json');
    return data.map(JadwalDokter.fromJson).toList();
  }

  Future<List<Obat>> fetchObat() async {
    final data = await _getList('$baseUrl/obat.json');
    return data.map(Obat.fromJson).toList();
  }

  Future<List<CatatanKeperawatan>> fetchCatatanKeperawatan() async {
    final data = await _getList('$baseUrl/catatan-keperawatan.json');
    return data.map(CatatanKeperawatan.fromJson).toList();
  }

  Future<List<HasilLab>> fetchLaboratorium() async {
    final data = await _getList('$baseUrl/laboratorium.json');
    return data.map(HasilLab.fromJson).toList();
  }

  Future<List<NotifikasiPasien>> fetchNotifikasi() async {
    final data = await _getList('$baseUrl/notifikasi.json');
    return data.map(NotifikasiPasien.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> _getList(String url) async {
    final response = await _client.get(Uri.parse(url)).timeout(_timeout);
    _checkStatus(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RemedServiceException(
          'Server menjawab dengan status ${response.statusCode}');
    }
  }

  void close() => _client.close();
}

class RemedServiceException implements Exception {
  RemedServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}
