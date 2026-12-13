import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// State global login & role pengguna (W3).
/// Mendengarkan authStateChanges() sehingga halaman utama hanya
/// terbuka setelah login dan tertutup otomatis saat logout (W7).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService) {
    // Aplikasi selalu dibuka dari halaman login: sesi tersimpan
    // dari pemakaian sebelumnya dimatikan, dan peristiwa "sudah
    // login" dari sesi lama itu diabaikan sampai logout (null)
    // tiba atau pengguna login manual.
    _tahanSesiAwal = true;
    _authService.logout();
    _subscription = _authService.authStateChanges().listen((user) {
      if (_tahanSesiAwal && user != null) return;
      if (user == null) _tahanSesiAwal = false;
      // Selama pendaftaran pasien, Firebase otomatis membuat sesi
      // login untuk akun yang baru dibuat lalu sesi itu dimatikan
      // lagi (signOut). Peristiwa "sudah login" sesaat itu tidak
      // boleh membuka dashboard: abaikan sampai peristiwa logout
      // (null) tiba, supaya halaman pendaftaran selalu kembali ke
      // halaman login dan pasien masuk secara manual.
      if (_tahanSesiRegistrasi && user != null) return;
      if (user == null) _tahanSesiRegistrasi = false;
      _user = user;
      notifyListeners();
    });
  }

  final AuthService _authService;
  late final StreamSubscription<AppUser?> _subscription;

  AppUser? _user;

  /// Menahan sesi otomatis sesudah registrasi agar tidak langsung
  /// masuk dashboard (lihat pendengar authStateChanges di atas).
  bool _tahanSesiRegistrasi = false;
  bool _tahanSesiAwal = false;
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    // Login manual selalu membuka penahan sesi registrasi/awal.
    _tahanSesiRegistrasi = false;
    _tahanSesiAwal = false;
    return _jalankan(() => _authService.login(email, password),
        pesanGagal: 'Email atau password salah');
  }

  /// Registrasi pasien. Setelah berhasil pengguna TIDAK langsung
  /// masuk dashboard; ia harus login terlebih dahulu.
  Future<bool> register(String nama, String email, String password,
      {String role = 'pasien', String spesialisasi = ''}) async {
    _tahanSesiRegistrasi = true;
    _loading = true;
    _error = null;
    notifyListeners();
    var ok = false;
    try {
      ok = await _authService.register(nama, email, password,
              role: role, spesialisasi: spesialisasi) !=
          null;
      if (!ok) _error = 'Registrasi gagal';
    } catch (e) {
      _error = e is StateError ? e.message : 'Gagal terhubung: $e';
    }
    _user = null;
    _loading = false;
    notifyListeners();
    return ok;
  }

  Future<bool> resetPassword(String email) async {
    _loading = true;
    _error = null;
    notifyListeners();
    var ok = false;
    try {
      await _authService.resetPassword(email);
      ok = true;
    } catch (e) {
      _error = e is StateError ? e.message : 'Gagal terhubung: $e';
    }
    _loading = false;
    notifyListeners();
    return ok;
  }

  /// Admin mendaftarkan dokter tanpa mengganti sesi admin.
  Future<bool> daftarkanDokter(
      String nama, String email, String password, String spesialisasi) async {
    _loading = true;
    _error = null;
    notifyListeners();
    var ok = false;
    try {
      ok = await _authService.daftarkanDokter(
              nama, email, password, spesialisasi) !=
          null;
      if (!ok) _error = 'Pendaftaran dokter gagal';
    } catch (e) {
      _error = e is StateError ? e.message : 'Gagal terhubung: $e';
    }
    _loading = false;
    notifyListeners();
    return ok;
  }

  /// Admin mendaftarkan akun pasien tanpa mengganti sesi admin.
  Future<bool> daftarkanPasien(
      String nama, String email, String password, String telepon) async {
    _loading = true;
    _error = null;
    notifyListeners();
    var ok = false;
    try {
      ok = await _authService.daftarkanPasien(nama, email, password, telepon) !=
          null;
      if (!ok) _error = 'Pendaftaran akun pasien gagal';
    } catch (e) {
      _error = e is StateError ? e.message : 'Gagal terhubung: $e';
    }
    _loading = false;
    notifyListeners();
    return ok;
  }

  /// Admin mendaftarkan perawat tanpa mengganti sesi admin.
  Future<bool> daftarkanPerawat(
      String nama, String email, String password, String unit) async {
    _loading = true;
    _error = null;
    notifyListeners();
    var ok = false;
    try {
      ok = await _authService.daftarkanPerawat(nama, email, password, unit) !=
          null;
      if (!ok) _error = 'Pendaftaran perawat gagal';
    } catch (e) {
      _error = e is StateError ? e.message : 'Gagal terhubung: $e';
    }
    _loading = false;
    notifyListeners();
    return ok;
  }

  Future<bool> _jalankan(Future<AppUser?> Function() aksi,
      {required String pesanGagal}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await aksi();
      if (_user == null) _error = pesanGagal;
    } catch (e) {
      _error = e is StateError ? e.message : 'Gagal terhubung: $e';
    }
    _loading = false;
    notifyListeners();
    return _user != null;
  }

  Future<void> logout() async {
    _tahanSesiRegistrasi = false;
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
