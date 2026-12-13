import 'package:flutter/foundation.dart';

import '../data/klinik_database.dart';
import '../models/klinik.dart';
import '../services/remed_service.dart';

/// State data klinik pendukung lima peran: poli, ruangan, jadwal
/// dokter, stok obat, catatan keperawatan, laboratorium, notifikasi.
///
/// Data awal dari API, perubahan di aplikasi disimpan lokal dan
/// menimpa salinan API dengan id yang sama. Koleksi yang endpoint
/// API-nya belum ter-push (404) tidak membuat aplikasi gagal:
/// koleksi itu memakai data lokal + data awal bawaan untuk
/// poli/ruangan/obat agar tetap bisa didemokan.
class KlinikProvider extends ChangeNotifier {
  KlinikProvider(this._service, this._store);
  final RemedService _service;
  final KlinikStore _store;

  List<Poli> poli = [];
  List<Ruangan> ruangan = [];
  List<JadwalDokter> jadwal = [];
  List<Obat> obat = [];
  List<CatatanKeperawatan> catatan = [];
  List<HasilLab> lab = [];
  List<NotifikasiPasien> notifikasi = [];
  List<Konsultasi> konsultasi = [];
  bool loading = false;

  static int idBaru() =>
      -(DateTime.now().millisecondsSinceEpoch % 100000000) - 1;

  Future<List<T>> _gabung<T>(
    String koleksi,
    Future<List<T>> Function() dariApi,
    T Function(Map<String, dynamic>) fromJson,
    int Function(T) idOf, {
    List<T> bawaan = const [],
  }) async {
    var api = <T>[];
    try {
      api = await dariApi();
    } catch (_) {
      // Endpoint belum ada / API tidak terjangkau: pakai lokal saja.
    }
    final lokal = (await _store.tampil(koleksi)).map(fromJson).toList();
    final idsLokal = lokal.map(idOf).toSet();
    final hasil = [
      ...lokal,
      ...api.where((e) => !idsLokal.contains(idOf(e))),
    ];
    if (hasil.isEmpty && bawaan.isNotEmpty) return [...bawaan];
    return hasil;
  }

  Future<void> muat() async {
    loading = true;
    notifyListeners();
    poli = await _gabung('poli', _service.fetchPoli, Poli.fromJson, (e) => e.id,
        bawaan: const [
          Poli(id: 1, nama: 'Poli Umum'),
          Poli(id: 2, nama: 'Poli Penyakit Dalam'),
          Poli(id: 3, nama: 'Poli Anak'),
          Poli(id: 4, nama: 'Poli Jantung'),
          Poli(id: 5, nama: 'Poli Bedah'),
          Poli(id: 6, nama: 'Poli Kandungan'),
        ]);
    ruangan = await _gabung(
        'ruangan', _service.fetchRuangan, Ruangan.fromJson, (e) => e.id,
        bawaan: const [
          Ruangan(id: 1, nama: 'Ruang Periksa 1', poli: 'Poli Umum'),
          Ruangan(id: 2, nama: 'Ruang Periksa 2', poli: 'Poli Penyakit Dalam'),
          Ruangan(id: 3, nama: 'Ruang Rawat A', kapasitas: '6 tempat tidur'),
          Ruangan(id: 4, nama: 'Ruang Rawat B', kapasitas: '6 tempat tidur'),
        ]);
    jadwal = await _gabung('jadwal', _service.fetchJadwalDokter,
        JadwalDokter.fromJson, (e) => e.id);
    obat = await _gabung('obat', _service.fetchObat, Obat.fromJson, (e) => e.id,
        bawaan: const [
          Obat(id: 1, nama: 'Paracetamol 500 mg', stok: 120, stokMinimum: 20),
          Obat(id: 2, nama: 'Metformin 500 mg', stok: 80, stokMinimum: 20),
          Obat(id: 3, nama: 'Amlodipine 5 mg', stok: 15, stokMinimum: 20),
          Obat(id: 4, nama: 'Amoxicillin 500 mg', stok: 60, stokMinimum: 20),
          Obat(id: 5, nama: 'Omeprazole 20 mg', stok: 45, stokMinimum: 10),
        ]);
    catatan = await _gabung('catatan', _service.fetchCatatanKeperawatan,
        CatatanKeperawatan.fromJson, (e) => e.id);
    lab = await _gabung(
        'lab', _service.fetchLaboratorium, HasilLab.fromJson, (e) => e.id);
    notifikasi = await _gabung('notifikasi', _service.fetchNotifikasi,
        NotifikasiPasien.fromJson, (e) => e.id);
    // Konsultasi hanya lokal (belum ada endpoint API-nya).
    konsultasi = await _gabung('konsultasi', () async => <Konsultasi>[],
        Konsultasi.fromJson, (e) => e.id);
    konsultasi.sort(_urutKonsultasi);
    loading = false;
    notifyListeners();
  }

  Future<void> simpanPoli(Poli item) async {
    await _store.simpan('poli', item.id, item.toJson());
    await muat();
  }

  Future<void> hapusPoli(int id) async {
    await _store.hapus('poli', id);
    poli = poli.where((e) => e.id != id).toList();
    notifyListeners();
  }

  Future<void> simpanRuangan(Ruangan item) async {
    await _store.simpan('ruangan', item.id, item.toJson());
    await muat();
  }

  Future<void> hapusRuangan(int id) async {
    await _store.hapus('ruangan', id);
    ruangan = ruangan.where((e) => e.id != id).toList();
    notifyListeners();
  }

  Future<void> simpanJadwal(JadwalDokter item) async {
    await _store.simpan('jadwal', item.id, item.toJson());
    await muat();
  }

  Future<void> hapusJadwal(int id) async {
    await _store.hapus('jadwal', id);
    jadwal = jadwal.where((e) => e.id != id).toList();
    notifyListeners();
  }

  Future<void> simpanObat(Obat item) async {
    await _store.simpan('obat', item.id, item.toJson());
    await muat();
  }

  Future<void> hapusObat(int id) async {
    await _store.hapus('obat', id);
    obat = obat.where((e) => e.id != id).toList();
    notifyListeners();
  }

  /// Obat masuk (+) / keluar (-) dicatat apoteker.
  Future<void> ubahStok(Obat item, int delta) =>
      simpanObat(item.copyWith(stok: (item.stok + delta).clamp(0, 1 << 30)));

  Future<void> simpanCatatan(CatatanKeperawatan item) async {
    await _store.simpan('catatan', item.id, item.toJson());
    await muat();
  }

  List<CatatanKeperawatan> catatanPasien(int pasienId) =>
      catatan.where((e) => e.pasienId == pasienId).toList();

  /// Catatan yang ditulis perawat ini sendiri.
  List<CatatanKeperawatan> catatanPerawat(String namaPerawat) => catatan
      .where((e) =>
          e.namaPerawat.trim().isNotEmpty &&
          e.namaPerawat.trim().toLowerCase() ==
              namaPerawat.trim().toLowerCase())
      .toList();

  /// Catatan milik pasien-pasien tertentu saja.
  List<CatatanKeperawatan> catatanPasienIds(Set<int> pasienIds) =>
      catatan.where((e) => pasienIds.contains(e.pasienId)).toList();

  /// Id pasien yang konsultasinya ditujukan ke dokter ini.
  Set<int> idPasienDokter(String namaDokter, {String spesialisasi = ''}) =>
      konsultasiDokter(namaDokter, spesialisasi: spesialisasi)
      .where((k) => k.status != 'Dibatalkan')
      .map((k) => k.pasienId)
      .toSet();

  /// Id pasien yang konsultasinya ditujukan ke perawat ini.
  Set<int> idPasienPerawat(String namaPerawat, {String unit = ''}) =>
      konsultasiPerawat(namaPerawat, unit: unit)
          .where((k) => k.status != 'Dibatalkan')
          .map((k) => k.pasienId)
          .toSet();

  /// Hapus catatan keliru: hilang dari perawat, dokter, pasien.
  Future<void> hapusCatatan(int id) async {
    await _store.hapus('catatan', id);
    catatan = catatan.where((e) => e.id != id).toList();
    notifyListeners();
  }

  Future<void> simpanLab(HasilLab item) async {
    await _store.simpan('lab', item.id, item.toJson());
    await muat();
  }

  List<HasilLab> labPasien(int pasienId) =>
      lab.where((e) => e.pasienId == pasienId).toList();

  /// Hasil lab milik pasien-pasien tertentu saja.
  List<HasilLab> labPasienIds(Set<int> pasienIds) =>
      lab.where((e) => pasienIds.contains(e.pasienId)).toList();

  Future<void> simpanNotifikasi(NotifikasiPasien item) async {
    await _store.simpan('notifikasi', item.id, item.toJson());
    await muat();
  }

  List<NotifikasiPasien> notifikasiPasien(int pasienId) =>
      notifikasi.where((e) => e.pasienId == pasienId).toList();

  /// Terbaru di atas: tanggal+jam konsultasi, lalu waktu dibuat.
  static int _urutKonsultasi(Konsultasi a, Konsultasi b) {
    final waktu = '${b.tanggal} ${b.jam}'.compareTo('${a.tanggal} ${a.jam}');
    if (waktu != 0) return waktu;
    return b.dibuatPada.compareTo(a.dibuatPada);
  }

  Future<Konsultasi> tambahKonsultasi(Konsultasi item) async {
    await _store.simpan('konsultasi', item.id, item.toJson());
    await muat();
    return item;
  }

  Future<void> ubahStatusKonsultasi(int id, String status) async {
    for (final item in konsultasi) {
      if (item.id == id) {
        await _store.simpan(
            'konsultasi', id, item.copyWith(status: status).toJson());
        break;
      }
    }
    await muat();
  }

  Future<void> hapusKonsultasi(int id) async {
    await _store.hapus('konsultasi', id);
    konsultasi = konsultasi.where((e) => e.id != id).toList();
    notifyListeners();
  }

  List<Konsultasi> konsultasiPasien(int pasienId) =>
      konsultasi.where((e) => e.pasienId == pasienId).toList();

  Konsultasi? konsultasiTerbaruPasien(int pasienId) {
    final daftar = konsultasiPasien(pasienId);
    return daftar.isEmpty ? null : daftar.first;
  }

  /// Konsultasi dokter: nama dokter tujuannya dokter ini ATAU
  /// poli konsultasinya sama dengan spesialisasi dokter ini.
  List<Konsultasi> konsultasiDokter(String namaDokter,
          {String spesialisasi = ''}) =>
      konsultasi.where((e) {
        final namaCocok = e.namaDokter.trim().isNotEmpty &&
            e.namaDokter.trim().toLowerCase() ==
                namaDokter.trim().toLowerCase();
        final poliCocok = spesialisasi.trim().isNotEmpty &&
            e.poli.trim().isNotEmpty &&
            _normalPoli(e.poli) == _normalPoli(spesialisasi);
        return namaCocok || poliCocok;
      }).toList();

  /// Total pasien berbeda yang konsultasinya ke poli ini.
  int jumlahPasienPoli(String namaPoli) => konsultasi
      .where((e) =>
          e.poli.trim().toLowerCase() == namaPoli.trim().toLowerCase() &&
          e.status != 'Dibatalkan')
      .map((e) => e.pasienId)
      .toSet()
      .length;

  static (int, int)? _rentangJam(String jam) {
    final angka = RegExp(r'(\d{1,2})[.:](\d{2})')
        .allMatches(jam)
        .map((m) => int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!))
        .toList();
    if (angka.isEmpty) return null;
    if (angka.length == 1) return (angka[0], angka[0] + 60);
    return (angka[0], angka[1] > angka[0] ? angka[1] : angka[0] + 60);
  }

  /// Pesan tabrakan jadwal (ruangan/dokter sama, hari sama,
  /// jam tumpang tindih), null bila aman.
  String? tabrakanJadwal(JadwalDokter baru) {
    final r = _rentangJam(baru.jam);
    for (final j in jadwal) {
      if (j.id == baru.id) continue;
      if (j.hari.trim().toLowerCase() != baru.hari.trim().toLowerCase()) {
        continue;
      }
      final rj = _rentangJam(j.jam);
      final tumpang = r == null || rj == null
          ? j.jam.trim() == baru.jam.trim()
          : r.$1 < rj.$2 && rj.$1 < r.$2;
      if (!tumpang) continue;
      if (baru.ruangan.trim().isNotEmpty &&
          j.ruangan.trim().toLowerCase() ==
              baru.ruangan.trim().toLowerCase()) {
        return '${baru.ruangan} sudah dipakai ${j.namaDokter} '
            '${j.hari} ${j.jam}. Pilih ruangan atau jam lain.';
      }
      if (j.namaDokter.trim().toLowerCase() ==
          baru.namaDokter.trim().toLowerCase()) {
        return '${baru.namaDokter} sudah punya jadwal ${j.hari} '
            '${j.jam} di ${j.ruangan}.';
      }
    }
    return null;
  }

  static String _normalPoli(String s) => s
      .trim()
      .toLowerCase()
      .replaceFirst(RegExp(r'^poli\s+'), '')
      .replaceAll(RegExp(r'\s+'), ' ');

  /// Konsultasi tanggung jawab perawat: nama perawat tujuannya
  /// perawat ini ATAU poli konsultasinya sama dengan unit
  /// perawat ini (mis. Poli Penyakit Dalam). Poli lain, mis.
  /// kandungan, tidak masuk perawat penyakit dalam.
  List<Konsultasi> konsultasiPerawat(String namaPerawat,
          {String unit = ''}) =>
      konsultasi.where((e) {
        final namaCocok = e.namaPerawat.trim().isNotEmpty &&
            e.namaPerawat.trim().toLowerCase() ==
                namaPerawat.trim().toLowerCase();
        final poliCocok = unit.trim().isNotEmpty &&
            e.poli.trim().isNotEmpty &&
            _normalPoli(e.poli) == _normalPoli(unit);
        return namaCocok || poliCocok;
      }).toList();
}
