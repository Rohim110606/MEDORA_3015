# API REMED 3015

Base URL: `https://raw.githubusercontent.com/rohim110606/remed-api/main/api`

| Endpoint | Isi |
|---|---|
| `GET /users.json` | Akun lima peran (admin, dokter, perawat, apoteker, pasien) + status |
| `GET /dokter.json` | Daftar dokter |
| `GET /perawat.json` | Daftar perawat |
| `GET /pasien.json` | Daftar pasien (+ status, poli, penanggung, jadwal kontrol, rawat inap) |
| `GET /rekam-medis.json` | Rekam medis (+ poli, ruangan, rencana, konsultasi, lab, tindak lanjut, koreksi diagnosis, verifikasi & penyerahan obat) |
| `GET /poli.json` | Data poli |
| `GET /ruangan.json` | Data ruangan |
| `GET /jadwal-dokter.json` | Jadwal dokter |
| `GET /obat.json` | Persediaan/stok obat |
| `GET /catatan-keperawatan.json` | Tanda vital dan catatan perawat |
| `GET /laboratorium.json` | Permintaan dan hasil laboratorium |
| `GET /notifikasi.json` | Notifikasi pemeriksaan pasien |

Riwayat per pasien dan detail rekam medis disaring dari
`rekam-medis.json` (tidak ada lagi file per pasien/per rekam).
Push zip API terbaru ke repo `rohim110606/remed-api` sebelum
menjalankan aplikasi agar endpoint baru tersedia; aplikasi tetap
berjalan dengan data lokal bila endpoint belum ada.
