# Struktur REMED 3015

```
lib/
  main.dart                 MultiProvider + Firebase + tema
  firebase_options.dart     konfigurasi Firebase pemilik
  models/
    app_user.dart           lima peran + status + unit perawat
    dokter.dart, pasien.dart
    rekam_medis.dart        diagnosis, resep, koreksi, verifikasi
    klinik.dart             poli, ruangan, jadwal, obat,
                            catatan keperawatan, lab, notifikasi
  services/
    remed_service.dart      semua HTTP ke API
    auth_service.dart       kontrak + login cadangan API
    firebase_auth_service.dart
  data/
    akun_database.dart      profil akun lokal
    pasien_database.dart    pasien lokal
    riwayat_database.dart   rekam medis lokal/tersimpan
    klinik_database.dart    data klinik lokal (remed_klinik.db)
    gabung_rekam_medis.dart gabung API + lokal
  providers/                auth, pasien, rekam_medis, tersimpan,
                            settings, klinik
  pages/
    auth_gate.dart          arahkan ke dashboard sesuai peran
    admin/                  dashboard, pasien, pengguna, administrasi
    dokter/                 dashboard, pasien, pemeriksaan, resep
    perawat/                dashboard perawat
    apoteker/               dashboard resep + stok obat
    pasien/                 dashboard pasien
    klinik/                 catatan keperawatan, laboratorium
  widgets/                  tile, foto, error, footer, menu peran
test/                       unit + widget test
docs/                       rancangan, API, struktur, Firebase, rilis
```
