# Rencana Push REMED — Minimal 15 Kali Push, Satu per Satu

Aturan mainnya: satu langkah = satu commit + satu `git push`.
Selesaikan push langkah ini sampai berhasil, baru lanjut langkah berikutnya.
Jangan memakai `git add .` di tengah jalan, karena itu akan memasukkan
semua file sekaligus dan sisa langkah jadi kosong.

## Persiapan (sekali saja, belum dihitung push)
```bash
cd remed
git init
git branch -M main
git remote add origin https://github.com/Rohim110606/REMED_3015.git
```

## 15 Langkah Push
1. `git add .gitignore README.md analysis_options.yaml` — init: setup proyek remed
2. `git add pubspec.yaml pubspec.lock` — chore: tambah dependensi provider, http, sqflite
3. `git add docs/RANCANGAN.md docs/STRUKTUR.md` — docs: tambah rancangan dan struktur aplikasi
4. `git add docs/API.md docs/PANDUAN_PUSH_GITHUB.md docs/RENCANA_15_PUSH.md docs/FIREBASE.md docs/RILIS_APK.md` — docs: tambah dokumentasi API remed
5. `git add assets` — feat: tambah logo dan gambar placeholder
6. `git add android` — feat: tambah konfigurasi android dan ikon aplikasi
7. `git add lib/models/app_user.dart lib/models/dokter.dart lib/models/pasien.dart` — feat: tambah model user, dokter, dan pasien
8. `git add lib/models/rekam_medis.dart` — feat: tambah model rekam medis dan detail penyakit
9. `git add lib/services/remed_service.dart` — feat: tambah layanan API rekam medis dari GitHub
10. `git add lib/services/auth_service.dart lib/services/firebase_auth_service.dart` — feat: tambah login Firebase admin, dokter, pasien
11. `git add lib/providers` — feat: tambah provider auth, rekam medis, dan pengaturan
12. `git add lib/data` — feat: tambah cache riwayat dengan SQLite
13. `git add lib/widgets` — feat: tambah widget tile rekam medis dan pasien
14. `git add lib/pages/login_page.dart lib/pages/register_page.dart lib/pages/auth_gate.dart lib/pages/settings_page.dart` — feat: tambah halaman login dan gerbang role
15. `git add lib/pages/detail_rekam_medis_page.dart lib/pages/tersimpan_page.dart lib/pages/pasien` — feat: tambah halaman riwayat dan detail penyakit pasien
16. `git add lib/pages/dokter lib/pages/semua_rekam_medis_page.dart` — feat: halaman dokter per spesialisasi, semua rekam medis, edit resep
17. `git add lib/pages/admin lib/pages/apoteker lib/main.dart` — feat: halaman admin, admin apoteker, dan titik masuk aplikasi
18. `git add test` — test: tambah tes unit model, service, dan widget

Setelah langkah 18, seluruh file sudah ter-push dalam 18 kali push
(melebihi syarat minimal 15). Pola tiap langkah selalu sama:
```bash
git add <file langkah ini>
git commit -m "<pesan commit langkah ini>"
git push -u origin main   # -u cukup di push pertama, berikutnya git push saja
git status                # cek: file langkah berikutnya masih untracked, itu normal
```

## Jika di tengah jalan ada file yang tidak sengaja ter-commit
Jangan panik dan jangan hapus repo. Lanjutkan saja langkah berikutnya
yang file-nya masih tersisa; yang penting total push mencapai 15.
Bila file habis sebelum 15 push, buat perubahan kecil yang nyata
(misalnya perbaiki README atau tambah catatan di docs), commit, push.
