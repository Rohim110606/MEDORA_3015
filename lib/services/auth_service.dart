import 'dart:async';

import '../data/akun_database.dart';
import '../models/app_user.dart';
import 'remed_service.dart';

/// Kontrak layanan autentikasi (W7).
/// Implementasi utama: FirebaseAuthService.
/// ApiAuthService adalah cadangan selama proyek Firebase belum
/// dikonfigurasi, agar aplikasi tetap dapat dijalankan/didemokan.
///
/// Lima peran pengguna REMED 3015:
/// - admin: dashboard, manajemen pasien & pengguna (membuat akun
///   dokter/perawat/pasien, mengatur status), data poli/jadwal/ruangan.
///   Admin TIDAK membuat diagnosis/resep dan tidak input tanda vital.
/// - dokter: pasien yang ditangani, pemeriksaan, diagnosis, resep,
///   catatan medis, laboratorium, tindak lanjut.
/// - perawat: tanda vital, keluhan, tindakan keperawatan, pemberian
///   obat, monitoring dan catatan perkembangan pasien.
/// - apoteker: verifikasi resep, stok obat, penyerahan obat, riwayat
///   penggunaan obat.
/// - pasien: hanya melihat profil, riwayat, obat, hasil pemeriksaan,
///   jadwal, dan notifikasi miliknya sendiri (read-only).
/// Akun dokter dan perawat hanya dibuat admin, agar orang luar tidak
/// dapat mengaku tenaga medis.
abstract class AuthService {
  Future<AppUser?> login(String email, String password);
  Future<AppUser?> register(String nama, String email, String password,
      {String role = 'pasien', String spesialisasi = ''});

  /// Admin mendaftarkan akun dokter. Tidak mengubah sesi admin
  /// yang sedang login.
  Future<AppUser?> daftarkanDokter(
      String nama, String email, String password, String spesialisasi);

  /// Admin mendaftarkan akun pasien beserta password sementaranya.
  /// Tidak mengubah sesi admin yang sedang login.
  Future<AppUser?> daftarkanPasien(
      String nama, String email, String password, String telepon);

  /// Admin mendaftarkan akun perawat (per unit tugas).
  Future<AppUser?> daftarkanPerawat(
      String nama, String email, String password, String unit);
  Future<void> logout();

  /// Mengirim email reset password (lupa password).
  Future<void> resetPassword(String email);
  Stream<AppUser?> authStateChanges();
}

/// Login cadangan: API users + akun apoteker tetap + akun lokal
/// hasil pendaftaran (dokter/pasien) di SQLite.
class ApiAuthService implements AuthService {
  ApiAuthService(this._service, this._akunStore);
  final RemedService _service;
  final AkunStore _akunStore;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  Future<AppUser?> login(String email, String password) async {
    final e = email.trim();
    AppUser? user;
    if (e == akunApoteker.email && password == akunApoteker.password) {
      user = akunApoteker;
    } else {
      final lokal = await _akunStore.cariEmail(e);
      if (lokal != null && lokal.password == password) {
        user = lokal;
      } else {
        final users = await _service.fetchUsers();
        for (final u in users) {
          if (u.email == e && u.password == password) user = u;
        }
      }
    }
    if (user != null && !user.aktif) {
      throw StateError('Akun Anda dinonaktifkan oleh admin');
    }
    if (user != null) _controller.add(user);
    return user;
  }

  @override
  Future<AppUser?> register(String nama, String email, String password,
      {String role = 'pasien', String spesialisasi = ''}) async {
    final e = email.trim();
    if (e == akunApoteker.email || role == 'admin' || role == 'apoteker') {
      throw StateError(
          'Admin dan admin apoteker tidak dapat didaftarkan dari aplikasi');
    }
    if (role == 'dokter' || role == 'perawat') {
      throw StateError(
          'Akun dokter dan perawat hanya dapat didaftarkan oleh admin');
    }
    if (await _akunStore.cariEmail(e) != null) {
      throw StateError('Email sudah terdaftar, silakan masuk');
    }
    final user = AppUser(
      id: -(DateTime.now().millisecondsSinceEpoch % 100000000) - 1,
      nama: nama.trim(),
      email: e,
      password: password,
      role: role,
      spesialisasi: role == 'dokter' ? spesialisasi : '',
    );
    await _akunStore.simpan(user);
    // Tidak langsung masuk dashboard: pasien harus login dulu.
    return user;
  }

  @override
  Future<AppUser?> daftarkanDokter(
      String nama, String email, String password, String spesialisasi) async {
    final e = email.trim();
    if (await _akunStore.cariEmail(e) != null) {
      throw StateError('Email sudah terdaftar');
    }
    final user = AppUser(
      id: -(DateTime.now().millisecondsSinceEpoch % 100000000) - 1,
      nama: nama.trim(),
      email: e,
      password: password,
      role: 'dokter',
      spesialisasi: spesialisasi,
    );
    await _akunStore.simpan(user);
    // Sesi admin tidak berubah: tidak ada _controller.add di sini.
    return user;
  }

  @override
  Future<AppUser?> daftarkanPasien(
      String nama, String email, String password, String telepon) async {
    final e = email.trim();
    final sudahAda = await _akunStore.cariEmail(e);
    if (sudahAda != null) {
      // Pasien sudah mendaftar sendiri: admin tinggal melengkapi
      // data pasien/No. RM dengan email yang sama.
      if (sudahAda.isPasien) return sudahAda;
      throw StateError('Email sudah terdaftar');
    }
    final user = AppUser(
      id: -(DateTime.now().millisecondsSinceEpoch % 100000000) - 1,
      nama: nama.trim(),
      email: e,
      password: password,
      role: 'pasien',
      telepon: telepon.trim(),
    );
    await _akunStore.simpan(user);
    // Sesi admin tidak berubah: tidak ada _controller.add di sini.
    return user;
  }

  @override
  Future<AppUser?> daftarkanPerawat(
      String nama, String email, String password, String unit) async {
    final e = email.trim();
    if (await _akunStore.cariEmail(e) != null) {
      throw StateError('Email sudah terdaftar');
    }
    final user = AppUser(
      id: -(DateTime.now().millisecondsSinceEpoch % 100000000) - 1,
      nama: nama.trim(),
      email: e,
      password: password,
      role: 'perawat',
      unit: unit,
    );
    await _akunStore.simpan(user);
    return user;
  }

  @override
  Future<void> resetPassword(String email) async {
    throw StateError(
        'Reset password hanya tersedia setelah Firebase terhubung');
  }

  @override
  Future<void> logout() async => _controller.add(null);
}
