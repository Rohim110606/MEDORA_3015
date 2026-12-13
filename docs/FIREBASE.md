# Konfigurasi Firebase Authentication (W7)

Kode login Firebase sudah ada di `lib/services/firebase_auth_service.dart`
(registrasi, login, logout, `authStateChanges()`, pesan error Bahasa
Indonesia). Yang belum ada adalah proyek Firebase milik sendiri —
ini wajib dikerjakan sendiri karena terikat akun Google masing-masing.

## Langkah (sekali, ±10 menit)
1. Buka https://console.firebase.google.com → Add project → nama bebas,
   misalnya `remed-3015`. Paket Spark (gratis) cukup.
2. Di proyek itu: Build → Authentication → Get started →
   Sign-in method → aktifkan **Email/Password**.
3. Di laptop, di folder proyek ini:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Pilih proyek Firebase tadi dan platform Android. Perintah ini membuat
   `lib/firebase_options.dart` dan `android/app/google-services.json`,
   serta memasang plugin google-services di Gradle.
4. Ubah inisialisasi di `lib/main.dart` menjadi:
   ```dart
   import 'firebase_options.dart';
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```
5. Buat akun uji untuk demo: daftar lewat halaman "Daftar" di aplikasi
   memakai email yang sama dengan data API, misalnya
   `rohim@pasien.id` (role pasien terbaca dari API berdasarkan email).
   Akun dokter/admin juga dibuat dengan cara yang sama memakai email
   `sarah@remed.id` / `admin@remed.id`.
6. Uji: daftar → keluar → masuk lagi → tutup aplikasi → buka lagi
   (harus tetap masuk karena sesi Firebase) → logout.

Selama langkah di atas belum dilakukan, aplikasi otomatis memakai login
cadangan dari API (`ApiAuthService`) agar tetap bisa dijalankan.
Jangan commit API key; `google-services.json` hasil flutterfire adalah
konfigurasi aplikasi dan memang ikut di repo Android.
