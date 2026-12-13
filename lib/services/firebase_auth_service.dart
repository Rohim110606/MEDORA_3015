import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart' as fc;

import '../data/akun_database.dart';
import '../models/app_user.dart';
import 'auth_service.dart';
import 'remed_service.dart';

/// Autentikasi email/password dengan Firebase Authentication (W7).
///
/// Firebase mengurus akun & sesi; role (admin/dokter/perawat/apoteker/pasien) dan data
/// profil diambil dari API berdasarkan email yang sama. Email yang
/// belum terdaftar di API diperlakukan sebagai pasien.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._service, this._akunStore, {fb.FirebaseAuth? auth})
      : _auth = auth ?? fb.FirebaseAuth.instance;

  final RemedService _service;
  final AkunStore _akunStore;
  final fb.FirebaseAuth _auth;

  Future<AppUser?> _profilDariEmail(fb.User? firebaseUser) async {
    if (firebaseUser == null) return null;
    final email = firebaseUser.email ?? '';
    if (email == akunApoteker.email) return akunApoteker;
    final lokal = await _akunStore.cariEmail(email);
    if (lokal != null) return lokal;
    try {
      final users = await _service.fetchUsers();
      for (final user in users) {
        if (user.email == email) return user;
      }
    } catch (_) {
      // API tidak terjangkau: tetap masuk sebagai pasien.
    }
    return AppUser(
      id: 0,
      nama: firebaseUser.displayName ?? email,
      email: email,
      password: '',
      role: 'pasien',
      foto: firebaseUser.photoURL ?? '',
    );
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap(_profilDariEmail);
  }

  @override
  Future<AppUser?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      final profil = await _profilDariEmail(cred.user);
      if (profil != null && !profil.aktif) {
        await _auth.signOut();
        throw StateError('Akun Anda dinonaktifkan oleh admin');
      }
      return profil;
    } on fb.FirebaseAuthException catch (e) {
      throw StateError(_pesanError(e.code));
    }
  }

  @override
  Future<AppUser?> register(String nama, String email, String password,
      {String role = 'pasien', String spesialisasi = ''}) async {
    if (role == 'admin' || role == 'apoteker') {
      throw StateError(
          'Admin dan admin apoteker tidak dapat didaftarkan dari aplikasi');
    }
    if (role == 'dokter' || role == 'perawat') {
      throw StateError(
          'Akun dokter dan perawat hanya dapat didaftarkan oleh admin');
    }
    fb.UserCredential? cred;
    try {
      cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      await cred.user?.updateDisplayName(nama.trim());
      // Profil role/spesialisasi disimpan lokal; password diurus Firebase.
      final profil = AppUser(
        id: 0,
        nama: nama.trim(),
        email: email.trim(),
        password: '',
        role: role,
        spesialisasi: role == 'dokter' ? spesialisasi : '',
      );
      await _akunStore.simpan(profil);
      return profil;
    } on fb.FirebaseAuthException catch (e) {
      throw StateError(_pesanError(e.code));
    } finally {
      // Firebase otomatis memasukkan pengguna yang baru mendaftar.
      // Sesi itu selalu dimatikan lagi di sini (juga bila langkah
      // sesudah pembuatan akun gagal), sehingga halaman pendaftaran
      // kembali ke halaman login dan pasien harus masuk manual.
      if (cred != null) await _auth.signOut();
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw StateError(_pesanError(e.code));
    }
  }

  /// Admin mendaftarkan akun (dokter/perawat/pasien) memakai aplikasi
  /// Firebase kedua (secondary app), sehingga sesi admin yang
  /// sedang login tidak terganti oleh akun yang baru dibuat.
  Future<AppUser?> _daftarkanOlehAdmin(
      String nama, String email, String password, String role,
      {String spesialisasi = '', String telepon = '', String unit = ''}) async {
    final e = email.trim();
    fc.FirebaseApp? appKedua;
    try {
      appKedua = await fc.Firebase.initializeApp(
        name: 'pendaftaran-oleh-admin',
        options: fc.Firebase.app().options,
      );
      final authKedua = fb.FirebaseAuth.instanceFor(app: appKedua);
      final cred = await authKedua.createUserWithEmailAndPassword(
          email: e, password: password);
      await cred.user?.updateDisplayName(nama.trim());
      await authKedua.signOut();
    } on fb.FirebaseAuthException catch (err) {
      if (err.code != 'email-already-in-use') {
        throw StateError(_pesanError(err.code));
      }
      // Akun Firebase sudah ada: profilnya tetap disimpan agar
      // perannya terbaca saat login.
    } finally {
      await appKedua?.delete();
    }
    final user = AppUser(
      id: 0,
      nama: nama.trim(),
      email: e,
      // Password sementara buatan admin disimpan lokal agar admin
      // dapat melihatnya lagi bila user lupa (Manajemen Pengguna).
      password: password,
      role: role,
      spesialisasi: spesialisasi,
      unit: unit,
      telepon: telepon.trim(),
    );
    await _akunStore.simpan(user);
    return user;
  }

  @override
  Future<AppUser?> daftarkanDokter(
          String nama, String email, String password, String spesialisasi) =>
      _daftarkanOlehAdmin(nama, email, password, 'dokter',
          spesialisasi: spesialisasi);

  @override
  Future<AppUser?> daftarkanPerawat(
          String nama, String email, String password, String unit) =>
      _daftarkanOlehAdmin(nama, email, password, 'perawat', unit: unit);

  @override
  Future<AppUser?> daftarkanPasien(
          String nama, String email, String password, String telepon) =>
      _daftarkanOlehAdmin(nama, email, password, 'pasien', telepon: telepon);

  @override
  Future<void> logout() => _auth.signOut();

  /// Pesan error dalam bahasa yang dimengerti pengguna (W7).
  String _pesanError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar, silakan masuk';
      case 'weak-password':
        return 'Password terlalu lemah, minimal 6 karakter';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      default:
        return 'Terjadi kesalahan, coba lagi';
    }
  }
}
