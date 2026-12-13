# MEDORA — Aplikasi Riwayat Rekam Medis (REMED 3015)

Aplikasi Flutter untuk melihat dan mengelola riwayat rekam medis,
dibangun sebagai Tugas Proyek Akhir Aplikasi Mobile (DIF61144) dan
Praktikum Aplikasi Mobile (DIF61145), Departemen Informatika,
Fakultas Teknologi Informasi, Universitas Andalas.

| Keterangan | Isi |
|---|---|
| Nama aplikasi (tampil di HP) | MEDORA 3015 |
| Nama proyek | REMED 3015 |
| Nama proyek | `remed_3015` |
| applicationId | `dev.appmob.rohim.remed_3015` |
| Pembuat | Abdur Rohim (2411533015) |
| Repositori aplikasi | https://github.com/Rohim110606/REMED_3015 |
| Repositori API | https://github.com/rohim110606/remed-api |

## Deskripsi

MEDORA mempunyai lima akun dengan hak akses berbeda:

| Pengguna | Hak akses |
|---|---|
| **Admin** | Dashboard jumlah pasien, dokter/perawat, statistik rekam medis; manajemen data pasien (tambah, ubah identitas, hapus/nonaktifkan, kelola No. RM); manajemen pengguna (membuat akun dokter, perawat, pasien, mengatur status dan hak akses); mengelola poli, jadwal dokter, dan ruangan. Admin tidak membuat diagnosis/resep dan tidak menginput tanda vital |
| **Dokter** | Pasien yang ditangani, jadwal pemeriksaan, riwayat konsultasi; identitas dan riwayat penyakit pasien, hasil pemeriksaan perawat; mencatat pemeriksaan, diagnosis (koreksi tercatat), rencana pengobatan, resep beserta dosis/aturan, catatan konsultasi, permintaan dan hasil laboratorium, tindak lanjut |
| **Perawat** | Pasien tanggung jawabnya, jadwal tugas, tindakan keperawatan; menginput tekanan darah, suhu, denyut jantung, saturasi oksigen, keluhan; mencatat pemberian obat, tindakan, perkembangan, instruksi dokter, laporan perubahan kondisi, dan catatan keperawatan |
| **Apoteker** | Resep masuk, menunggu verifikasi, diproses, sudah diserahkan, informasi stok; verifikasi kelengkapan/dosis/aturan/interaksi/duplikasi terapi dan catatan verifikasi; manajemen persediaan obat, obat masuk/keluar, kedaluwarsa, peringatan stok menipis; pencatatan penyerahan dan riwayat penggunaan obat |
| **Pasien** | Profil, No. RM, pemeriksaan terakhir, riwayat diagnosis/pemeriksaan/tindakan/rawat inap, resep dan aturan pakai, hasil laboratorium/penunjang, jadwal kontrol/konsultasi, notifikasi pemeriksaan (read-only, hanya miliknya) |

Akun dokter dan perawat hanya dibuat admin. Akun pasien dibuat admin
dengan password sementara. Akun yang dinonaktifkan admin tidak dapat login.

Setiap rekam medis berisi keluhan, diagnosa beserta kode ICD-10,
detail penyakit (deskripsi, penyebab, gejala, komplikasi), tanda
vital, tindakan, resep obat, dan catatan dokter. Pasien dapat
menyimpan rekam medis ke penyimpanan lokal (SQLite) agar tetap bisa
dibuka setelah aplikasi ditutup.

## Fitur Wajib (W1–W10)

| Kode | Fitur | Implementasi di REMED 3015 |
|---|---|---|
| W1 | Navigasi & passing data | Login, daftar, detail, pengaturan/profil; data rekam medis dikirim antarhalaman lewat constructor |
| W2 | List/grid & gambar | Semua dashboard dan daftar data dapat ditampilkan sebagai grid dua kolom atau list satu kolom (tombol ikon kanan atas, tersimpan di SharedPreferences); foto profil network dengan `loadingBuilder`/`errorBuilder`, logo aset lokal, font kustom Poppins |
| W3 | State bersama (Provider) | `AuthProvider`, `RekamMedisProvider`, `TersimpanProvider`, `SettingsProvider` dipakai di dua halaman atau lebih |
| W4 | Integrasi REST API | Model `fromJson`, HTTP di `RemedService`, cek `statusCode`, timeout 10 detik, keadaan loading/data/kosong/error dengan tombol coba lagi |
| W5 | Penyimpanan lokal | `shared_preferences` untuk tema & tampilan; SQLite (`sqflite`) tambah/tampil/hapus rekam medis tersimpan |
| W6 | Animasi & gesture | Hero daftar → detail, `AnimatedSwitcher` tombol simpan, pull-to-refresh, swipe-to-delete |
| W7 | Autentikasi Firebase | Registrasi, login, logout email/password Firebase Authentication, `authStateChanges()`, pesan error Bahasa Indonesia (lihat `docs/FIREBASE.md`) |
| W8 | Pengujian | Unit test model & provider, test service dengan `MockClient`, widget test login; `flutter analyze` tanpa error |
| W9 | APK rilis | Signing keystore sendiri via `android/key.properties` (tidak di-commit), nama & ikon aplikasi sendiri, izin INTERNET (lihat `docs/RILIS_APK.md`) |
| W10 | Identitas proyek | Nama proyek `remed_3015`, applicationId `dev.appmob.rohim.remed_3015`, label aplikasi "MEDORA 3015" |

## Tampilan Grid/List

Semua bagian aplikasi memakai pola tampilan yang sama seperti
ResepKu: kepala halaman berwarna berisi penjelasan fungsi bagian
itu, lalu kartu-kartu berikon dengan judul dan keterangan fungsi.
Tombol ikon kotak/daftar di kanan atas setiap halaman mengganti
seluruh menu dan daftar data antara **grid dua kolom** dan **list
satu kolom**; pilihan itu tersimpan di HP (`is_grid`) dan berlaku
di semua halaman lima peran, daftar pasien/pengguna, poli/jadwal/
ruangan, stok obat, catatan keperawatan, laboratorium, riwayat,
detail rekam medis, dan data tersimpan lokal.

## Arsitektur

Alur data mengikuti pola modul praktikum:

```
Widget (pages/widgets)
   │  context.watch (tampilan) / context.read (aksi)
   ▼
Provider (ChangeNotifier)
   │
   ├── Service ──► REST API (JSON di GitHub, raw.githubusercontent.com)
   ├── Service ──► Firebase Authentication
   └── Database ─► SQLite (sqflite) + SharedPreferences
```

Struktur folder:

```
lib/
  main.dart        MultiProvider, tema, inisialisasi Firebase
  models/          app_user, dokter, pasien, rekam_medis, klinik
                   (poli, ruangan, jadwal, obat, catatan keperawatan,
                   laboratorium, notifikasi)
  services/        remed_service (API), auth_service, firebase_auth_service
  data/            SQLite: riwayat, pasien, akun, klinik (remed_klinik.db)
  providers/       auth, pasien, rekam_medis, tersimpan, settings, klinik
  pages/           login, register, auth_gate, detail, tersimpan, settings,
                   admin/, dokter/, perawat/, apoteker/, pasien/, klinik/
  widgets/         tile, foto profil, error view, footer, menu peran
test/              unit test dan widget test
docs/              rancangan, struktur, API, Firebase, rilis APK, rencana push
```

## API

Data diambil dari file JSON buatan sendiri yang di-host di GitHub
(sesuai ketentuan tugas), dibaca melalui `raw.githubusercontent.com`
tanpa API key:

```
Base URL: https://raw.githubusercontent.com/rohim110606/remed-api/main/api
```

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/users.json` | Semua user lima peran + status |
| GET | `/dokter.json` | Daftar dokter |
| GET | `/perawat.json` | Daftar perawat |
| GET | `/pasien.json` | Daftar pasien |
| GET | `/rekam-medis.json` | Semua rekam medis (detail dan riwayat per pasien disaring dari sini) |
| GET | `/poli.json` | Data poli |
| GET | `/ruangan.json` | Data ruangan |
| GET | `/jadwal-dokter.json` | Jadwal dokter |
| GET | `/obat.json` | Persediaan/stok obat |
| GET | `/catatan-keperawatan.json` | Tanda vital dan catatan perawat |
| GET | `/laboratorium.json` | Permintaan dan hasil laboratorium |
| GET | `/notifikasi.json` | Notifikasi pemeriksaan pasien |

Contoh satu rekam medis di `GET /rekam-medis.json` (disingkat):

```json
{
  "id": 1,
  "pasien_id": 1,
  "dokter_id": 1,
  "nama_pasien": "Abdur Rohim",
  "nama_dokter": "dr. Sarah Wijaya, Sp.PD",
  "tanggal_kunjungan": "2026-11-10",
  "keluhan": "Sering haus, sering buang air kecil, mudah lelah",
  "diagnosa": "Diabetes Melitus Tipe 2",
  "kode_icd10": "E11",
  "penyakit": {
    "nama": "Diabetes Melitus Tipe 2",
    "kategori": "Metabolik / Endokrin",
    "deskripsi": "Kondisi kronis ketika tubuh tidak dapat menggunakan insulin secara efektif",
    "gejala": ["Sering haus", "Sering buang air kecil", "Mudah lelah"]
  },
  "tanda_vital": { "gula_darah": "214 mg/dL" },
  "resep": [{ "nama_obat": "Metformin 500 mg", "dosis": "2x1" }],
  "status": "Selesai"
}
```

Penanganan error: status selain 2xx dilempar sebagai
`RemedServiceException`, timeout 10 detik, dan halaman daftar
menampilkan error state dengan tombol **Coba Lagi**.

## Penyimpanan Lokal

Database SQLite `remed_3015.db` versi 1:

| Tabel | Kolom |
|---|---|
| `riwayat` | `id` INTEGER PRIMARY KEY, `pasien_id` INTEGER, `json` TEXT |

Key `shared_preferences`: `is_dark` (mode gelap), `is_grid`
(tampilan grid/list).

## Akun Awal

Aplikasi dimulai tanpa akun dokter dan pasien dummy. Hanya dua
akun awal yang ada:

| Role | Email | Password |
|---|---|---|
| Admin | admin@remed.id | admin123 |
| Admin Apoteker | apoteker@remed.id | apoteker123 |

Akun dokter dan perawat didaftarkan oleh admin (per spesialisasi /
unit tugas); keduanya tidak dapat daftar sendiri. Pasien dapat
mendaftar sendiri lewat tautan **Daftar** di halaman login; setelah
tombol Daftar ditekan aplikasi kembali ke halaman login dan pasien
masuk secara manual. Data pasien dan No. RM-nya langsung dibuat
otomatis dan terhubung ke akunnya lewat email, sehingga pasien yang
sama langsung tampil di data pasien admin, daftar pasien
dokter/perawat, dan dashboard pasien. Admin dapat melengkapi
identitasnya tanpa membuat data ganda dan tanpa mengubah No. RM. Admin menambah **konsultasi** pasien dari menu titik tiga di
Manajemen Data Pasien: tujuan pendaftaran (poli, dokter, perawat,
ruangan) dan waktu berlakunya (tanggal + jam). Setiap konsultasi
tersimpan sebagai data baru (status Menunggu), tampil sebagai
konsultasi terbaru di dashboard pasien, masuk ke menu Konsultasi
Masuk dokter tujuan dan Jadwal Konsultasi perawat, dan jadi Selesai
setelah dokter mencatat pemeriksaan dari konsultasi itu. Riwayat
rekam medis pasien tampil semuanya, terbaru di atas. Di **Manajemen Pengguna**, admin mengetuk nama user untuk melihat
password sementara yang tersimpan (ikon mata), mengatur ulang
password sementara, atau mengirim email reset password Firebase
bila user lupa sandinya. Password akun Firebase sendiri tidak bisa
dilihat karena tersimpan terenkripsi di Firebase; jalurnya adalah
email reset tersebut. Admin juga dapat membuatkan akun pasien
beserta password sementaranya lewat menu **Daftarkan Pasien Baru**.

- Data Administrasi: tiap poli menampilkan total pasiennya; jadwal dokter dipilih dari dokter/poli/ruangan terdaftar dan ditolak bila ruangan atau dokter bertabrakan hari/jam; status pengerjaan pasien (Menunggu, Siap Ditangani, Sedang Ditangani, Selesai) hanya diubah perawat, bukan admin/dokter.

- Perawat hanya melihat pasien/konsultasi yang ditujukan ke dia sesuai poli/spesialisnya; catatan kondisi keliru dapat dihapus perawat dan hilang dari dokter serta pasien; blok Jadwal Tugas & Pemeriksaan perawat dan blok Riwayat Rekam Medis dashboard pasien dihapus (riwayat ada di Konsultasi Terbaru/Saya).

- Pasien tanggung jawab perawat: nama perawat tujuan cocok atau poli konsultasi sama dengan unit perawat (pasien Poli Penyakit Dalam masuk perawat unit itu; poli lain tidak bocor).
