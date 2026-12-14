import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remed_3015/data/akun_database.dart';
import 'package:remed_3015/data/klinik_database.dart';
import 'package:remed_3015/models/app_user.dart';
import 'package:remed_3015/models/klinik.dart';
import 'package:remed_3015/models/rekam_medis.dart';
import 'package:remed_3015/providers/klinik_provider.dart';
import 'package:remed_3015/services/auth_service.dart';
import 'package:remed_3015/services/remed_service.dart';

class MemoryAkunStore implements AkunStore {
  final _data = <String, AppUser>{};
  @override
  Future<void> simpan(AppUser user) async => _data[user.email] = user;
  @override
  Future<AppUser?> cariEmail(String email) async => _data[email];
  @override
  Future<List<AppUser>> tampilDokter() async =>
      _data.values.where((u) => u.isDokter).toList();
  @override
  Future<List<AppUser>> tampilSemua() async => _data.values.toList();
  @override
  Future<void> hapus(String email) async => _data.remove(email);
}

class MemoryKlinikStore implements KlinikStore {
  final _data = <String, Map<int, Map<String, dynamic>>>{};
  @override
  Future<void> simpan(
          String koleksi, int id, Map<String, dynamic> json) async =>
      _data.putIfAbsent(koleksi, () => {})[id] = json;
  @override
  Future<List<Map<String, dynamic>>> tampil(String koleksi) async =>
      (_data[koleksi] ?? {}).values.toList();
  @override
  Future<void> hapus(String koleksi, int id) async =>
      _data[koleksi]?.remove(id);
}

void main() {
  test('Perawat tidak dapat daftar sendiri; admin yang mendaftarkan', () async {
    final auth = ApiAuthService(RemedService(), MemoryAkunStore());
    expect(
      () => auth.register('Penyusup', 'usil2@mail.id', 'rahasia123',
          role: 'perawat'),
      throwsStateError,
    );
    final perawat = await auth.daftarkanPerawat(
        'Ns. Sari', 'sari@remed.id', 'perawat123', 'Poli Umum');
    expect(perawat?.isPerawat, isTrue);
    expect(perawat?.unit, 'Poli Umum');
    final masuk = await auth.login('sari@remed.id', 'perawat123');
    expect(masuk?.isPerawat, isTrue);
  });

  test('Akun nonaktif tidak dapat login', () async {
    final store = MemoryAkunStore();
    final auth = ApiAuthService(RemedService(), store);
    final user = await auth.daftarkanPerawat(
        'Ns. Budi', 'budi@remed.id', 'perawat123', 'IGD');
    await store.simpan(user!.copyWith(status: 'Nonaktif'));
    expect(() => auth.login('budi@remed.id', 'perawat123'), throwsStateError);
  });

  test('Status resep lama dinormalisasi ke alur verifikasi apoteker', () {
    expect(normalisasiStatusResep('Menunggu'), 'Menunggu Verifikasi');
    expect(normalisasiStatusResep('Disiapkan'), 'Diproses');
    expect(normalisasiStatusResep('Selesai'), 'Diserahkan');
    final rm = RekamMedis.fromJson({
      'id': 1,
      'pasien_id': 1,
      'dokter_id': 1,
      'nama_pasien': 'A',
      'nama_dokter': 'B',
      'tanggal_kunjungan': '2026-12-12',
      'keluhan': 'x',
      'diagnosa': 'y',
      'penyakit': {'nama': 'y'},
      'status_resep': 'Menunggu',
      'koreksi_diagnosis': ['2026-12-12: dikoreksi'],
      'verifikasi_resep': 'Terverifikasi',
    });
    expect(rm.statusResep, 'Menunggu Verifikasi');
    expect(rm.koreksiDiagnosis.single, contains('dikoreksi'));
    expect(rm.toJson()['verifikasi_resep'], 'Terverifikasi');
  });

  test('Obat: stok menipis dan kedaluwarsa terdeteksi', () {
    const obat = Obat(
        id: 1,
        nama: 'Contoh',
        stok: 5,
        stokMinimum: 10,
        tanggalKedaluwarsa: '2020-01-01');
    expect(obat.stokMenipis, isTrue);
    expect(obat.kedaluwarsa, isTrue);
  });

  test('KlinikProvider: catatan perawat tersimpan dan terbaca per pasien',
      () async {
    final client =
        MockClient((request) async => http.Response(jsonEncode([]), 200));
    final provider =
        KlinikProvider(RemedService(client: client), MemoryKlinikStore());
    await provider.muat();
    // Data awal poli/ruangan/obat tersedia walau API kosong.
    expect(provider.poli, isNotEmpty);
    expect(provider.obat, isNotEmpty);
    await provider.simpanCatatan(const CatatanKeperawatan(
      id: -1,
      pasienId: 7,
      namaPasien: 'Pasien Uji',
      tekananDarah: '120/80',
      suhuTubuh: '36,5 C',
      keluhan: 'Pusing',
    ));
    expect(
        provider.catatanPasien(7).single.tandaVitalRingkas, contains('120/80'));
    expect(provider.catatanPasien(99), isEmpty);
  });

  test('fetchRiwayatPasien menyaring rekam-medis.json, bukan file lama',
      () async {
    final urls = <String>[];
    final client = MockClient((request) async {
      urls.add(request.url.toString());
      return http.Response(
          jsonEncode([
            {
              'id': 1,
              'pasien_id': 7,
              'dokter_id': 1,
              'nama_pasien': 'A',
              'nama_dokter': 'B',
              'tanggal_kunjungan': '2026-12-12',
              'keluhan': 'x',
              'diagnosa': 'y',
              'penyakit': {'nama': 'y'},
            },
            {
              'id': 2,
              'pasien_id': 8,
              'dokter_id': 1,
              'nama_pasien': 'C',
              'nama_dokter': 'B',
              'tanggal_kunjungan': '2026-12-12',
              'keluhan': 'x',
              'diagnosa': 'z',
              'penyakit': {'nama': 'z'},
            },
          ]),
          200);
    });
    final hasil = await RemedService(client: client).fetchRiwayatPasien(7);
    expect(hasil.single.id, 1);
    expect(urls.single, endsWith('/rekam-medis.json'));
  });
}
