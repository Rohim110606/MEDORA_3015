# Rancangan REMED 3015 — Lima Akun

## Hak Akses

| Fitur | Admin | Dokter | Perawat | Apoteker | Pasien |
|---|---|---|---|---|---|
| Mengelola akun | Ya | Tidak | Tidak | Tidak | Tidak |
| Mengelola identitas pasien | Ya | Terbatas | Tidak | Tidak | Tidak |
| Melihat data pasien | Terbatas | Ya | Ya | Terbatas (resep) | Miliknya |
| Input tanda vital | Tidak | Ya | Ya | Tidak | Tidak |
| Membuat diagnosis | Tidak | Ya | Tidak | Tidak | Tidak |
| Membuat resep | Tidak | Ya | Tidak | Tidak | Tidak |
| Verifikasi resep | Tidak | Tidak | Tidak | Ya | Tidak |
| Mengelola stok obat | Tidak | Tidak | Tidak | Ya | Tidak |
| Mencatat penyerahan obat | Tidak | Tidak | Terbatas | Ya | Tidak |
| Mencatat tindakan keperawatan | Tidak | Terbatas | Ya | Tidak | Tidak |
| Melihat riwayat obat | Terbatas | Ya | Terbatas | Ya | Miliknya |
| Melihat riwayat medis | Terbatas | Ya | Terbatas | Terbatas | Miliknya |

## Alur

1. Admin mendaftarkan pasien (No. RM otomatis, akun + password
   sementara), dokter per spesialisasi, dan perawat per unit.
   Admin juga mengatur poli, jadwal dokter, ruangan, status akun,
   dan hak akses.
2. Perawat mencatat tanda vital, keluhan, tindakan, pemberian obat,
   perkembangan, dan laporan perubahan kondisi pasien.
3. Dokter melihat hasil perawat, mencatat pemeriksaan, diagnosis
   (koreksi tercatat), rencana pengobatan, resep, catatan
   konsultasi, permintaan laboratorium, dan tindak lanjut.
4. Apoteker memverifikasi resep (kelengkapan, dosis, aturan pakai,
   interaksi, duplikasi terapi), mengelola stok, lalu mencatat
   penyerahan obat. Status resep: Menunggu Verifikasi -> Diproses
   -> Diserahkan.
5. Pasien melihat profil, No. RM, riwayat, obat, hasil lab, jadwal
   kontrol, dan notifikasi miliknya.

Data awal dibaca dari API raw GitHub (GET). Perubahan di aplikasi
disimpan di SQLite perangkat (remed_3015.db dan remed_klinik.db)
sebagai salinan lokal yang menimpa API dengan id yang sama.
