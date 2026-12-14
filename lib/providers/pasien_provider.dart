import 'package:flutter/foundation.dart';

import '../data/pasien_database.dart';
import '../models/pasien.dart';
import '../services/remed_service.dart';

/// State daftar pasien: gabungan data API dan pasien yang baru
/// didaftarkan admin (tersimpan lokal). Dipakai halaman Admin
/// dan halaman Daftar Pasien milik Dokter.
class PasienProvider extends ChangeNotifier {
  PasienProvider(this._service, this._store);
  final RemedService _service;
  final PasienStore _store;

  List<Pasien> _dariApi = [];
  List<Pasien> _lokal = [];
  bool _loading = false;
  String? _error;

  /// Salinan lokal menimpa API dengan id yang sama (hasil edit /
  /// penonaktifan admin); status 'Dihapus' adalah penanda hapus.
  List<Pasien> get items {
    final idsLokal = _lokal.map((e) => e.id).toSet();
    return [
      ..._lokal,
      ..._dariApi.where((e) => !idsLokal.contains(e.id)),
    ].where((e) => e.status != 'Dihapus').toList();
  }

  bool get loading => _loading;
  String? get error => _error;

  /// Pasien lokal ditandai id negatif agar tidak bentrok dengan id API.
  bool isLokal(Pasien pasien) => pasien.id < 0;

  Future<void> muat() async {
    _loading = true;
    notifyListeners();
    try {
      _dariApi = await _service.fetchPasien();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _lokal = await _store.tampil();
    _loading = false;
    notifyListeners();
  }

  /// Mendaftarkan pasien baru (dilakukan admin).
  /// Nomor rekam medis dibuat otomatis melanjutkan nomor terakhir.
  Future<Pasien> daftarkan({
    required String nama,
    required String nik,
    required String tanggalLahir,
    required String jenisKelamin,
    required String golonganDarah,
    required String alamat,
    required String telepon,
    required String alergi,
    String email = '',
    String poli = '',
    String dokterPenanggung = '',
    String perawatPenanggung = '',
    String jadwalKontrol = '',
  }) async {
    // Pasien yang sudah mendaftar sendiri (atau sudah ada datanya)
    // tidak dibuatkan data kedua: data lamanya dilengkapi dan
    // No. RM-nya tetap sama, dicocokkan lewat email akun login.
    if (email.trim().isNotEmpty) {
      await muat();
      final lama = _cariEmailTermasukDihapus(email);
      if (lama != null) {
        final dilengkapi = lama.copyWith(
          nama: nama.isEmpty ? lama.nama : nama,
          nik: nik.isEmpty ? lama.nik : nik,
          tanggalLahir: tanggalLahir.isEmpty ? lama.tanggalLahir : tanggalLahir,
          jenisKelamin: jenisKelamin.isEmpty ? lama.jenisKelamin : jenisKelamin,
          golonganDarah:
              golonganDarah.isEmpty ? lama.golonganDarah : golonganDarah,
          alamat: alamat.isEmpty ? lama.alamat : alamat,
          telepon: telepon.isEmpty ? lama.telepon : telepon,
          alergi: alergi.isEmpty ? lama.alergi : alergi,
          poli: poli.isEmpty ? lama.poli : poli,
          dokterPenanggung: dokterPenanggung.isEmpty
              ? lama.dokterPenanggung
              : dokterPenanggung,
          perawatPenanggung: perawatPenanggung.isEmpty
              ? lama.perawatPenanggung
              : perawatPenanggung,
          jadwalKontrol:
              jadwalKontrol.isEmpty ? lama.jadwalKontrol : jadwalKontrol,
          // Pasien yang pernah dihapus admin diaktifkan kembali
          // sebagai data yang sama (id dan No. RM tetap), bukan
          // dibuatkan data kedua untuk email yang sama.
          status: 'Aktif',
        );
        await simpanPerubahan(dilengkapi);
        return dilengkapi;
      }
    }
    var nomorTerbesar = 0;
    for (final pasien in items) {
      final angka = int.tryParse(pasien.noRm.split('-').last);
      if (angka != null && angka > nomorTerbesar) nomorTerbesar = angka;
    }
    final nomorUrut = nomorTerbesar + 1;
    final pasien = Pasien(
      id: -(DateTime.now().millisecondsSinceEpoch % 100000000) - 1,
      userId: 0,
      nama: nama,
      noRm: 'RM-2026-${nomorUrut.toString().padLeft(3, '0')}',
      nik: nik,
      tanggalLahir: tanggalLahir,
      jenisKelamin: jenisKelamin,
      golonganDarah: golonganDarah,
      alamat: alamat,
      telepon: telepon,
      alergi: alergi,
      email: email.trim(),
      poli: poli,
      dokterPenanggung: dokterPenanggung,
      perawatPenanggung: perawatPenanggung,
      jadwalKontrol: jadwalKontrol,
    );
    await _store.tambah(pasien);
    _lokal = await _store.tampil();
    notifyListeners();
    return pasien;
  }

  /// Pasien mendaftar sendiri dari halaman login: data pasiennya
  /// langsung dibuat (No. RM otomatis) dan terhubung ke akunnya
  /// lewat email, sehingga langsung tampil di data pasien admin,
  /// daftar pasien dokter/perawat, dan dashboard pasien itu sendiri.
  /// Bila datanya sudah ada, data lama yang dipakai.
  Future<Pasien> daftarkanMandiri(String nama, String email) {
    return daftarkan(
      nama: nama.trim(),
      nik: '',
      tanggalLahir: '',
      jenisKelamin: '',
      golonganDarah: '',
      alamat: '',
      telepon: '',
      alergi: '',
      email: email.trim(),
    );
  }

  /// Data pasien milik akun login dengan email ini.
  Pasien? cariEmail(String email) {
    for (final pasien in items) {
      if (pasien.email.toLowerCase() == email.trim().toLowerCase()) {
        return pasien;
      }
    }
    return null;
  }

  /// Admin mengubah identitas / status pasien (termasuk pasien API:
  /// perubahan disimpan sebagai salinan lokal yang menimpa API).
  Future<void> simpanPerubahan(Pasien pasien) async {
    await _store.tambah(pasien);
    _lokal = await _store.tampil();
    notifyListeners();
  }

  /// Data pasien dengan email ini termasuk yang sudah dihapus
  /// admin, untuk mengaktifkan kembali data yang sama.
  Pasien? _cariEmailTermasukDihapus(String email) {
    final idsLokal = _lokal.map((e) => e.id).toSet();
    final semua = [
      ..._lokal,
      ..._dariApi.where((e) => !idsLokal.contains(e.id)),
    ];
    for (final pasien in semua) {
      if (pasien.email.toLowerCase() == email.trim().toLowerCase()) {
        return pasien;
      }
    }
    return null;
  }

  /// Admin menghapus data pasien sesuai kebijakan. Data tidak
  /// dibuang permanen melainkan ditandai 'Dihapus' agar tidak
  /// tampil di daftar, No. RM-nya tidak dipakai ulang, dan bila
  /// pasien yang sama didaftarkan lagi dengan email yang sama,
  /// data lama ini yang diaktifkan kembali (tidak dobel).
  Future<void> hapus(Pasien pasien) async {
    await _store.tambah(pasien.copyWith(status: 'Dihapus'));
    _lokal = await _store.tampil();
    notifyListeners();
  }

  Future<void> hapusLokal(int id) async {
    await _store.hapus(id);
    _lokal = await _store.tampil();
    notifyListeners();
  }
}
