# Panduan Push ke GitHub (seperti repo eSurat pada screenshot)

Isi zip `remed-siap-push.zip` adalah ISI repo (bukan folder di dalam folder).
Struktur akhirnya di GitHub akan terlihat persis seperti screenshot:
android/, assets/, docs/, lib/, test/, .gitignore, README.md,
analysis_options.yaml, pubspec.lock, pubspec.yaml

## Cara Web (tanpa Git)
1. Buat repository baru di github.com, nama bebas, contoh: `remed`
   (jangan centang Add README, karena paket ini sudah punya README).
2. Klik "uploading an existing file".
3. Drag SEMUA isi paket ini (folder android, assets, docs, lib, test,
   dan semua file di root) sekaligus.
   Catatan: GitHub web membatasi 100 file per upload & tidak menerima
   folder kosong — bila gagal, pakai cara Git di bawah.
4. Tulis pesan commit, klik Commit changes.

## Cara Git (disarankan, bisa meniru 5 commit seperti contoh)
```bash
flutter pub get          # menghasilkan pubspec.lock & .dart_tool (jangan di-commit)
git init
git add . && git commit -m "init: setup proyek remed dan label REMED"
git add lib/theme* assets pubspec.yaml 2>/dev/null; git add . && git commit -m "feat: tambah tema, logo, dan ikon aplikasi"
git add docs && git commit -m "docs: tambah rancangan dan struktur aplikasi"
git add lib && git commit -m "feat: kerangka daftar rekam medis dari API dengan keadaan tampil"
git add test && git commit -m "test: tambah tes unit model dan provider"
git branch -M main
git remote add origin https://github.com/Rohim110606/REMED_3015.git
git push -u origin main
```

## Sebelum push pertama
Jalankan sekali di komputer:
```bash
flutter pub get
flutter analyze
flutter test
```
`pubspec.lock` akan terbentuk otomatis dari `flutter pub get`.
